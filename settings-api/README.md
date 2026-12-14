# SettingsService

The `SettingsService` is the **typed key/value store** that holds the configuration of a program.
Keys are dotted strings, values are typed, and every read can fall back to a default.
It works the same on **MetaTrader 4 (MT4)** and **MetaTrader 5 (MT5)**.

The service does not care where values come from: EA inputs, a file or a remote source all fill it through `set(...)`.

---

## ✨ Features

- Typed values: `string`, `int`, `long`, `double`, `bool`, `datetime`
- Reads with a default when the key is missing
- One shared instance per program through `SettingsServiceFactory`

---

## 📦 Class Overview

```
class SettingsService : public Metadata {
public:
    virtual string getName();
    virtual bool has(string key);

    // inherited from Metadata
    void set(string key, <type> value);
    string   getValue(string key, string defaultVal);
    int      getIntValue(string key, int defaultVal);
    long     getLongValue(string key, long defaultVal);
    double   getDoubleValue(string key, double defaultVal);
    bool     getBoolValue(string key, bool defaultVal);
    datetime getDatetimeValue(string key);
    void remove(string key);
};

class SettingsServiceFactory {
public:
    static SettingsService* get();     // created on first use
    static void destroy();             // call from OnDeinit
};
```

---

## 🔑 Key conventions

| Prefix | Meaning |
|---|---|
| `position.*` | defaults for new positions (volume, stop loss, take profit, …) |
| `module.<type>.enabled` | turns a plugin on (see `plugin-api`) |
| `module.<type>.<param>` | parameters of a plugin |
| `module.<type>.hooks.<event>.enabled` / `.priority` | one hook of a plugin |

---

## Usage

```
SettingsService* settings = SettingsServiceFactory::get();

settings.set("position.volume", 0.01);
double volume = settings.getDoubleValue("position.volume", 0.01);

if(settings.has("position.magic"))
   Print(settings.getIntValue("position.magic"));

// OnDeinit
SettingsServiceFactory::destroy();
```
