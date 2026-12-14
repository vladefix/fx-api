//+------------------------------------------------------------------+
//|                                                 signal-input.mqh |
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

#include <vladefix/fx-api/signal-api/signal-provider.mqh>

//+------------------------------------------------------------------+
//+ When the state of a provider counts as a vote.                   |
//+  ON_CHANGE: only in the evaluation where the state changes       |
//+             (a crossover, a SuperTrend turning); NONE afterwards.|
//+  ON_STATE:  as long as the state holds ("ADX above 25").         |
//+------------------------------------------------------------------+
enum SignalTrigger {
   SIGNAL_TRIGGER_ON_CHANGE = 0,
   SIGNAL_TRIGGER_ON_STATE  = 1
};

SignalTrigger ParseSignalTrigger(string name) {
   return name == "on-state" ? SIGNAL_TRIGGER_ON_STATE : SIGNAL_TRIGGER_ON_CHANGE;
}

//+------------------------------------------------------------------+
//+ A provider used as input of the signal, with its trigger.        |
//+                                                                  |
//+ evaluate() asks the provider for its state and returns the vote  |
//+  that counts in this evaluation. The first evaluation of an      |
//+  ON_CHANGE input only learns the state: it never votes, so a     |
//+  restart does not open on an old crossover.                      |
//+ While the provider is not ready the input votes NONE and keeps   |
//+  its state: the first ready evaluation is the one that learns.   |
//+                                                                  |
//+ Owns the provider.                                               |
//+------------------------------------------------------------------+
class SignalInput {

private:
   SignalProvider* provider;
   SignalTrigger trigger;
   SignalVote lastState;
   SignalVote lastVote;
   bool started;

public:
   SignalInput(SignalProvider* _provider, SignalTrigger _trigger) {
      provider = _provider;
      trigger = _trigger;
      lastState = SIGNAL_VOTE_NONE;
      lastVote = SIGNAL_VOTE_NONE;
      started = false;
   };

   ~SignalInput() {
      if(CheckPointer(provider) == POINTER_DYNAMIC) {
         provider.destroy();
         delete provider;
      }
   };

   SignalProvider* getProvider() {
      return provider;
   }

   string getId() {
      return provider.getId();
   }

   SignalTrigger getTrigger() {
      return trigger;
   }

   //+---------------------------------------------------------------+
   //| The vote of this evaluation                                   |
   //+---------------------------------------------------------------+
   SignalVote evaluate() {
      if(! provider.isReady()) {
         lastVote = SIGNAL_VOTE_NONE;
         return lastVote;
      }
      SignalVote state = provider.vote();
      if(trigger == SIGNAL_TRIGGER_ON_STATE)
         lastVote = state;
      else
         lastVote = (started && state != lastState) ? state : SIGNAL_VOTE_NONE;
      lastState = state;
      started = true;
      return lastVote;
   }

   //+---------------------------------------------------------------+
   //| Vote and state of the last evaluation (for details and stats) |
   //+---------------------------------------------------------------+
   SignalVote getLastVote() {
      return lastVote;
   }

   SignalVote getLastState() {
      return lastState;
   }

   //+---------------------------------------------------------------+
   //| Restores the state after a restart (persistState)             |
   //+---------------------------------------------------------------+
   void restoreState(SignalVote state) {
      lastState = state;
      started = true;
   }
};
