# Trade API

The trade API runs the **life of market positions**: opening, changing stops, closing, and following them tick by tick.
It works the same on **MetaTrader 4 (MT4)** and **MetaTrader 5 (MT5)**: only the `TradeExecutor` changes between platforms.

Modules change trading in two ways:

- **events** decide *when*: a filter on `position.before-open` blocks an opening, an exit rule on `position.on-check-close` closes a trade;
- **decorators** decide *what an operation means* for a trade: a hedging module ignores stops, a recovery module adds its own state, a virtual stop module keeps the stop away from the broker.

---

## ✨ Features

- `Trade` interface with only what every trade has; module data in `getProperties()` or in a decorator
- `TradeDecorator`: wraps a trade, delegates everything, overrides what it needs; no copied data
- Decorators chosen per trade (`applies()`), stacked in priority order, found back with `TradeLayer<T>::find()`
- `TradeManager` publishing the `position.*` events of `event-api`
- `TradeStore` of open trades with counts and totals per direction
- `TradeExecutor` for MT4 (orders) and MT5 (positions, via `CTrade`), selected at compile time
- Resume after a restart with `restore()`

---

## 📦 Class Overview

```
enum TradeDirection { TRADE_DIRECTION_BUY = 0, TRADE_DIRECTION_SELL = 1 };

class Trade : public Component {               // interface
    ticket, symbol, direction, magic, comment
    volume, stopLoss, takeProfit
    openPrice, openTime, profit, closePrice, closeTime
    virtual Metadata* getProperties() = 0;
    bool isOpen();  bool isBuy();
};
class BasicTrade : public Trade { ... };        // the data

class TradeDecorator : public Trade {           // delegates to the wrapped trade
    TradeDecorator(Trade* inner);               // owns it
    Trade* getInner();
};
template <typename W> class TradeLayer { static W* find(Trade* trade); };

class TradeDecoratorFactory : public Component {
    TradeDecoratorFactory(string name, int priority = 100);
    virtual bool applies(Trade* trade);         // default: every trade
    virtual TradeDecorator* decorate(Trade* trade) = 0;
};

class TradeManager : public Component {
    TradeManager(EventBus* bus, TradeExecutor* executor);
    void   setMagicNumber(long magic);
    bool   registerDecorator(TradeDecoratorFactory* factory);   // owns it
    Trade* newTrade(string symbol, TradeDirection direction, double volume);
    Trade* open(Trade* trade);                  // returns the stored trade or NULL
    bool   modify(Trade* trade, double stopLoss, double takeProfit);
    bool   close(Trade* trade, string reason = "");
    int    closeAll(string reason = "", int direction = -1);
    void   onTick();
    int    restore(string symbol);
    TradeStore* getStore();
};

class TradeExecutor : public Component {        // platform/mt4-*, platform/mt5-*
    virtual bool open(Trade* trade) = 0;
    virtual bool close(Trade* trade) = 0;
    virtual bool modify(Trade* trade) = 0;
    virtual bool refresh(Trade* trade) = 0;     // false once the broker closed it
    virtual int  loadOpenTrades(string symbol, long magic, Trade* &found[]) = 0;
};
class TradeExecutorFactory { static TradeExecutor* get(); static void destroy(); };

class TradeEvent : public Event { Trade* getTrade(); };
Trade* GetEventTrade(Event* event);
```

---

## 🔄 Life of a trade

| Step | What happens | Events |
|---|---|---|
| `newTrade()` | a `BasicTrade` with the manager's magic number | |
| `open()` | decorators applied, then sent to the broker and stored | `position.before-open` (**REJECT blocks it**), `position.after-open` |
| `modify()` | stops set through the decorators, then sent if they changed | |
| `onTick()` | each trade refreshed from the broker | `position.on-trade-tick`, `position.on-check-close` (its event manager, registered by the trade manager, closes the trade on **ACCEPT**; REJECT or no decision keeps it) |
| closed by broker or `close()` | trade removed from the store and deleted | `position.after-close` |

Ownership: `open()` always takes the trade; on refusal it deletes it. **Use the pointer `open()` returns**: with decorators it is not the one you passed. After `position.after-close` the trade is deleted.

---

## 🧅 Decorators

A factory with a **lower priority wraps first** and sits close to the data. A **higher priority wraps last**, sees every call first and can stop it.

```
class HedgeTrade : public TradeDecorator {
public:
   HedgeTrade(Trade* inner) : TradeDecorator(inner) {};
   virtual void setStopLoss(double price) {}      // stops belong to the hedging module
   virtual void setTakeProfit(double price) {}
};

class HedgeTradeFactory : public TradeDecoratorFactory {
public:
   HedgeTradeFactory() : TradeDecoratorFactory("hedge", 20) {};
   virtual bool applies(Trade* trade) { return trade.getProperties().getValue("group") == "hedge"; }
   virtual TradeDecorator* decorate(Trade* trade) { return new HedgeTrade(trade); }
};
```

---

## Usage

```
EventBus* bus = EventBusFactory::get();
TradeManager* manager = new TradeManager(bus, TradeExecutorFactory::get());
manager.setMagicNumber(12345);
manager.registerDecorator(new HedgeTradeFactory());
manager.restore(_Symbol);

// OnTick
Trade* trade = manager.open(manager.newTrade(_Symbol, TRADE_DIRECTION_BUY, 0.01));
if(trade != NULL)
   manager.modify(trade, trade.getOpenPrice() - 0.0050, trade.getOpenPrice() + 0.0100);
manager.onTick();

// OnDeinit
delete manager;
TradeExecutorFactory::destroy();
EventBusFactory::destroy();
```
