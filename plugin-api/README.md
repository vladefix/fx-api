# Plugin API

A plugin is a **module that adds behaviour to a program by listening to events**.
Plugins are compiled into the program but stay **off until settings turn them on**, and each of their hooks can be switched off or reordered from settings too.
This makes a program configurable without recompiling it.

It works the same on **MetaTrader 4 (MT4)** and **MetaTrader 5 (MT5)** and builds on `settings-api` and `event-api`.

---

## ✨ Features

- One settings namespace per plugin type: `module.<type>.*`
- Plugins off by default: being compiled in is not enough to run
- Per-hook control from settings: `module.<type>.hooks.<event>.enabled` and `.priority`
- Start in priority order, stop in reverse order
- Services passed to the plugin (`bind(bus, settings)`), no hidden singletons inside plugins

---

## 📦 Class Overview

```
class Plugin : public Component {
protected:
    string key(string suffix);                                   // "module.<type>.<suffix>"
    bool isHookEnabled(string eventType, bool defaultEnabled = true);
    int  getHookPriority(string eventType, int defaultPriority);
    bool subscribeHook(EventListener* listener, bool defaultEnabled = true);
public:
    Plugin(string type);
    string getType();
    virtual string getName();
    virtual int  getPriority();                                  // start order, default 100
    void bind(EventBus* bus, SettingsService* settings);
    virtual void initialize() = 0;                               // read settings, subscribe hooks
    virtual void destroy(int reason);
};

class PluginFactory : public Component {
public:
    PluginFactory(string type);
    string getType();
    virtual bool enabled(SettingsService* settings);             // "module.<type>.enabled", default false
    virtual Plugin* create() = 0;
};

class PluginRegistry : public Component {
public:
    bool register(PluginFactory* factory);                       // owns it; one per type
    bool isRegistered(string type);
    int  start(EventBus* bus, SettingsService* settings);        // returns plugins started
    void stop(int reason);
    bool isActive(string type);
    int  countActive();
};
```

---

## 🔑 Settings read by the API

| Key | Default | Effect |
|---|---|---|
| `module.<type>.enabled` | `false` | the registry starts the plugin |
| `module.<type>.hooks.<event>.enabled` | `true` | `subscribeHook` subscribes or drops the listener |
| `module.<type>.hooks.<event>.priority` | listener priority | `subscribeHook` overrides the priority |

---

## Usage

```
class MaxSpreadPlugin : public Plugin {
public:
   MaxSpreadPlugin() : Plugin("max-spread") {};
   virtual void initialize() {
      subscribeHook(new MaxSpreadListener(settings.getDoubleValue(key("max"), 3.0)));
   }
};

class MaxSpreadPluginFactory : public PluginFactory {
public:
   MaxSpreadPluginFactory() : PluginFactory("max-spread") {};
   virtual Plugin* create() { return new MaxSpreadPlugin(); }
};

// OnInit
SettingsService* settings = SettingsServiceFactory::get();
settings.set("module.max-spread.enabled", true);
settings.set("module.max-spread.max", 2.5);

PluginRegistry* registry = new PluginRegistry();
registry.register(new MaxSpreadPluginFactory());
registry.start(EventBusFactory::get(), settings);

// OnDeinit
registry.stop(reason);
delete registry;
EventBusFactory::destroy();
SettingsServiceFactory::destroy();
```
