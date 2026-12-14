# Signal API

The signal API defines **how a program decides to enter the market** from several inputs.
Every input **votes** long, short or none; an engine combines the votes into a **decision** with a direction, a score and a risk multiplier.

The API fixes the contract: what a vote is, when it counts, how inputs are created from settings, what a decision holds.
**How votes are combined** (weights, thresholds, ties, risk by score) is left to the `SignalEngine` implementation.

It works the same on **MetaTrader 4 (MT4)** and **MetaTrader 5 (MT5)**. There is no platform code here: each provider must work on both platforms.

---

## ✨ Features

- `SignalProvider`: one source of votes (indicator, pattern, module), configured from settings
- Two triggers: **on-change** (a crossover counts once) and **on-state** (a condition counts while it holds)
- No vote at the first evaluation of an on-change input, so a restart never opens on an old crossover
- Providers created by catalog type, or offered by an active module (`fromModule` inputs)
- `Line` and `CrossOver`: any two lines (indicator buffers, prices, fixed levels) compared on closed candles: the cross as a signal, the last cross as a trend
- `SignalDecision` with scores, risk multiplier and the vote of each input, ready to store on the trade for statistics

---

## 📦 Class Overview

```
enum SignalVote    { SIGNAL_VOTE_SHORT = -1, SIGNAL_VOTE_NONE = 0, SIGNAL_VOTE_LONG = 1 };
enum SignalTrigger { SIGNAL_TRIGGER_ON_CHANGE, SIGNAL_TRIGGER_ON_STATE };

ENUM_TIMEFRAMES ParseTimeframe(string name);          // "M15", "H4", ... else PERIOD_CURRENT
SignalTrigger   ParseSignalTrigger(string name);      // "on-change" | "on-state"
string          SignalVoteToString(SignalVote vote);  // "long" | "short" | "none"

class SignalProvider : public Component {
protected:
    string key(string suffix);                        // "signal.inputs.<id>.<suffix>"
public:
    SignalProvider(string type, string id);
    string getId();  string getType();
    string getSymbol();  ENUM_TIMEFRAMES getTimeframe();
    void bind(SettingsService* settings);             // reads the timeframe
    virtual bool initialize();                        // false = cannot work
    virtual bool isReady();                           // false = no data yet
    virtual SignalVote vote() = 0;                    // the state seen now
    virtual void destroy();
};

class SignalInput {                                   // owns the provider
    SignalInput(SignalProvider* provider, SignalTrigger trigger);
    SignalVote evaluate();                            // the vote that counts now
    SignalVote getLastVote();  SignalVote getLastState();
    void restoreState(SignalVote state);              // after a restart
};

class SignalProviderFactory : public Component {
    SignalProviderFactory(string type);
    virtual SignalProvider* create(string id) = 0;
};

class SignalProviderRegistry : public Component {
    bool register(SignalProviderFactory* factory);    // one per type, owned
    SignalProvider* create(string type, string id, SettingsService* settings);
    bool offer(SignalProvider* provider);             // from a module, by id
    SignalProvider* take(string id);                  // caller owns it
};

class SignalDecision {
    SignalVote getDirection();  bool isEntry();
    double getScore();  double getScoreLong();  double getScoreShort();
    double getRiskMultiplier();  datetime getTime();
    SignalVote getInputVote(string id);
    void writeTo(Metadata* target);                   // e.g. trade.getProperties()
};

class SignalEngine : public Component {               // owns its inputs
    virtual bool addInput(SignalInput* input);
    int countInputs();  SignalInput* getInput(int index);  SignalInput* getInput(string id);
    virtual bool evaluate(SignalDecision* decision) = 0;
};
```

---

## 〰 Lines and crossovers

```
class Line      { virtual double at(int shift) = 0; }   // EMPTY_VALUE when there is no data
class FixedLine : public Line { FixedLine(double level); }

class CrossOver {
    CrossOver(Line* a, Line* b);                       // the lines stay owned by the caller
    int signal(int shift = 1);                         // +1 A crossed above B on that bar, -1 below, 0 none
    int trend(int shift = 1);                          // direction of the last cross: +1 A above B since then
    int lastCross(int shift, int maxBars, int &barsAgo);
}
// CROSSOVER_UP 1, CROSSOVER_DOWN -1, CROSSOVER_NONE 0, CROSSOVER_UNKNOWN -2 (a value is missing)
```

A **line** is anything with a value on every bar; the program implements it over its indicators, the framework only compares.

- **signal** is the event: it holds on the one closed candle where A goes from one side of B to the other. A candle where A equals B is not a cross: the side before counts.
- **trend** is the remembered result: the side of the last cross. It is read from the bars, not kept in a variable, so it is the same after a restart and has no blind first call.
- Crosses are judged on closed candles (shift 1 = last closed), never inside one: on ticks a crossover can flip several times in a few seconds.
- Each line reads its own timeframe: price on H1 against an EMA on H4 works; the cross fires on the candle of the faster line.

```mql5
class EmaLine : public Line { /* at(shift): the EMA on the bar at shift */ };

EmaLine fast(50), slow(200);
CrossOver cross(GetPointer(fast), GetPointer(slow));
if(cross.signal() == CROSSOVER_UP) { /* golden cross on the last closed candle */ }
if(cross.trend() == CROSSOVER_DOWN) { /* below since the last cross */ }
```

---

## ⏱ Triggers

The same provider states over seven evaluations:

| State seen | L | L | L | – | – | S | S |
|---|---|---|---|---|---|---|---|
| **on-state** vote | L | L | L | – | – | S | S |
| **on-change** vote | – | – | – | – | – | S | – |

The first on-change evaluation only learns the state. Use `restoreState()` to resume a known state after a restart.

While `isReady()` is false (indicator still calculating, not enough bars) the input votes none and keeps its state: missing data is never mistaken for a "none" state, so it cannot fake a change when the data arrives.

---

## 🔑 Settings

| Key | Meaning |
|---|---|
| `signal.inputs.<id>.timeframe` | timeframe of the input (`M1` … `MN1`, default: chart) |
| `signal.inputs.<id>.<param>` | parameters of the provider type |

---

## 📐 Contract of an engine

- `evaluate()` resets the decision and evaluates **every input exactly once**, so on-change inputs keep track of their state.
- It fills the score of both directions, the direction to enter (or none), the risk multiplier and the vote of each input.
- It returns `decision.isEntry()`.

---

## Usage

```
class AboveMaProvider : public SignalProvider {
   int period;
public:
   AboveMaProvider(string id) : SignalProvider("above-ma", id) {};
   virtual bool initialize() { period = settings.getIntValue(key("period"), 50); return period > 0; }
   virtual SignalVote vote() { /* compare the last closed bar with the average */ return SIGNAL_VOTE_NONE; }
};
class AboveMaFactory : public SignalProviderFactory {
public:
   AboveMaFactory() : SignalProviderFactory("above-ma") {};
   virtual SignalProvider* create(string id) { return new AboveMaProvider(id); }
};

SignalProviderRegistry* registry = new SignalProviderRegistry();
registry.register(new AboveMaFactory());

SignalProvider* provider = registry.create("above-ma", "in-trend", settings);
engine.addInput(new SignalInput(provider, SIGNAL_TRIGGER_ON_STATE));

// on each new candle
SignalDecision* decision = new SignalDecision();
if(engine.evaluate(decision)) {
   Trade* trade = manager.newTrade(_Symbol, decision.getDirection() == SIGNAL_VOTE_LONG ? TRADE_DIRECTION_BUY : TRADE_DIRECTION_SELL, volume);
   decision.writeTo(trade.getProperties());
   manager.open(trade);
}
delete decision;
```
