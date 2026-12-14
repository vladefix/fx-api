//+------------------------------------------------------------------+
//|                                                signal-engine.mqh |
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

#include <vladefix/fx-api/core-api/metadata.mqh>
#include <vladefix/fx-api/signal-api/signal-input.mqh>

//+------------------------------------------------------------------+
//+ Result of one evaluation of the signal.                          |
//+                                                                  |
//+  getDirection()       LONG / SHORT to open, NONE to stay out     |
//+  getScore()           score of the chosen direction              |
//+  getScoreLong/Short() scores of both directions                  |
//+  getRiskMultiplier()  how much risk this score is worth (1 = the |
//+                       base risk)                                 |
//+  getInputVote(id)     what each input voted                      |
//+------------------------------------------------------------------+
class SignalDecision {

private:
   SignalVote direction;
   double scoreLong;
   double scoreShort;
   double riskMultiplier;
   datetime time;
   Metadata* votes;

public:
   SignalDecision() {
      votes = new Metadata();
      reset();
   };

   ~SignalDecision() {
      delete votes;
   };

   //+---------------------------------------------------------------+
   //| Back to "no signal"                                           |
   //+---------------------------------------------------------------+
   void reset() {
      direction = SIGNAL_VOTE_NONE;
      scoreLong = 0;
      scoreShort = 0;
      riskMultiplier = 0;
      time = 0;
      delete votes;
      votes = new Metadata();
   }

   SignalVote getDirection()                   { return direction; }
   void       setDirection(SignalVote _dir)    { direction = _dir; }
   double     getScoreLong()                   { return scoreLong; }
   void       setScoreLong(double _score)      { scoreLong = _score; }
   double     getScoreShort()                  { return scoreShort; }
   void       setScoreShort(double _score)     { scoreShort = _score; }
   double     getRiskMultiplier()              { return riskMultiplier; }
   void       setRiskMultiplier(double _mult)  { riskMultiplier = _mult; }
   datetime   getTime()                        { return time; }
   void       setTime(datetime _time)          { time = _time; }

   double getScore() {
      if(direction == SIGNAL_VOTE_LONG)  return scoreLong;
      if(direction == SIGNAL_VOTE_SHORT) return scoreShort;
      return 0;
   }

   bool isEntry() {
      return direction != SIGNAL_VOTE_NONE;
   }

   void setInputVote(string id, SignalVote vote) {
      votes.set(id, (int)vote);
   }

   SignalVote getInputVote(string id) {
      return (SignalVote)votes.getIntValue(id, SIGNAL_VOTE_NONE);
   }

   //+---------------------------------------------------------------+
   //| Writes the decision into trade properties, for statistics:    |
   //|  signal.direction, signal.score, signal.score-long,           |
   //|  signal.score-short, signal.risk-multiplier,                  |
   //|  signal.inputs.<id> (vote of each input)                      |
   //+---------------------------------------------------------------+
   void writeTo(Metadata* target) {
      target.set("signal.direction", SignalVoteToString(direction));
      target.set("signal.score", getScore());
      target.set("signal.score-long", scoreLong);
      target.set("signal.score-short", scoreShort);
      target.set("signal.risk-multiplier", riskMultiplier);
      int n = votes.size();
      for(int i = 0; i < n; i++) {
         string id = votes.getByIndex(i);
         target.set("signal.inputs." + id, votes.getIntValue(id));
      }
   }
};

//+------------------------------------------------------------------+
//+ Turns the votes of the inputs into a decision.                   |
//+                                                                  |
//+ The API fixes what an engine receives (inputs) and returns (a    |
//+  SignalDecision); how votes are combined (weights, thresholds,   |
//+  ties, risk) is up to the implementation.                        |
//+                                                                  |
//+ evaluate() must evaluate EVERY input exactly once per call, so   |
//+  that ON_CHANGE inputs keep track of their state.                |
//+ Owns its inputs.                                                 |
//+------------------------------------------------------------------+
class SignalEngine : public Component {

protected:
   SignalInput* inputs[];

public:
   SignalEngine() {};

   ~SignalEngine() {
      int n = ArraySize(inputs);
      for(int i = 0; i < n; i++) {
         if(CheckPointer(inputs[i]) == POINTER_DYNAMIC)
            delete inputs[i];
      }
      ArrayFree(inputs);
   };

   virtual string getName() {
      return "signal-engine";
   }

   //+---------------------------------------------------------------+
   //| Adds an input; one with the same id is rejected and deleted   |
   //+---------------------------------------------------------------+
   virtual bool addInput(SignalInput* signalInput) {
      if(signalInput == NULL || CheckPointer(signalInput) == POINTER_INVALID)
         return false;
      if(getInput(signalInput.getId()) != NULL) {
         PrintFormat("%s: signal input '%s' already added", __FUNCTION__, signalInput.getId());
         delete signalInput;
         return false;
      }
      int n = ArraySize(inputs);
      ArrayResize(inputs, n + 1);
      inputs[n] = signalInput;
      return true;
   }

   int countInputs() {
      return ArraySize(inputs);
   }

   SignalInput* getInput(int index) {
      if(index < 0 || index >= ArraySize(inputs))
         return NULL;
      return inputs[index];
   }

   SignalInput* getInput(string id) {
      int n = ArraySize(inputs);
      for(int i = 0; i < n; i++) {
         if(inputs[i].getId() == id)
            return inputs[i];
      }
      return NULL;
   }

   //+---------------------------------------------------------------+
   //| Evaluates the inputs and fills the decision (reset first).    |
   //| Returns true if the decision is an entry.                     |
   //+---------------------------------------------------------------+
   virtual bool evaluate(SignalDecision* decision) = 0;
};
