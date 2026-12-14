//+------------------------------------------------------------------+
//|                                                       plugin.mqh |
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
#include <vladefix/fx-api/event-api/event-bus.mqh>
#include <vladefix/fx-api/settings-api/settings-service.mqh>

#define FX_PLUGIN_DEFAULT_PRIORITY 100

//+------------------------------------------------------------------+
//+ A module that adds behaviour to a program by listening to events.|
//+                                                                  |
//+ Every plugin has a type (e.g. "breakeven-system"). Its settings  |
//+  live under "module.<type>.":                                    |
//+   module.<type>.enabled                    turned on/off         |
//+   module.<type>.<param>                    its parameters        |
//+   module.<type>.hooks.<event>.enabled      one hook on/off       |
//+   module.<type>.hooks.<event>.priority     one hook order        |
//+                                                                  |
//+ Lifecycle, driven by the PluginRegistry:                         |
//+   bind(bus, settings) -> initialize() -> ... -> destroy(reason)  |
//+ initialize() subscribes listeners with subscribeHook(), so that  |
//+  each hook can be switched off or reordered from settings.       |
//+------------------------------------------------------------------+
class Plugin : public Component {

protected:
   string type;
   EventBus* bus;
   SettingsService* settings;

   //+---------------------------------------------------------------+
   //| Settings key of this plugin: "module.<type>.<suffix>"         |
   //+---------------------------------------------------------------+
   string key(string suffix) {
      return "module." + type + "." + suffix;
   }

   //+---------------------------------------------------------------+
   //| True unless "module.<type>.hooks.<event>.enabled" is false    |
   //+---------------------------------------------------------------+
   bool isHookEnabled(string eventType, bool defaultEnabled = true) {
      return settings.getBoolValue(key("hooks." + eventType + ".enabled"), defaultEnabled);
   }

   //+---------------------------------------------------------------+
   //| "module.<type>.hooks.<event>.priority", or the default        |
   //+---------------------------------------------------------------+
   int getHookPriority(string eventType, int defaultPriority) {
      return settings.getIntValue(key("hooks." + eventType + ".priority"), defaultPriority);
   }

   //+---------------------------------------------------------------+
   //| Subscribes the listener if its hook is enabled, applying the  |
   //|  configured priority; otherwise deletes it.                   |
   //| Returns true if the listener was subscribed.                  |
   //+---------------------------------------------------------------+
   bool subscribeHook(EventListener* listener, bool defaultEnabled = true) {
      string eventType = listener.getType();
      if(! isHookEnabled(eventType, defaultEnabled)) {
         delete listener;
         return false;
      }
      listener.setPriority(getHookPriority(eventType, listener.getPriority()));
      bus.subscribe(listener);
      return true;
   }

public:
   Plugin(string _type) {
      type = _type;
      bus = NULL;
      settings = NULL;
   };
   ~Plugin() {};

   //+---------------------------------------------------------------+
   //| Catalog type of the plugin                                    |
   //+---------------------------------------------------------------+
   string getType() {
      return type;
   }

   virtual string getName() {
      return type;
   }

   //+---------------------------------------------------------------+
   //| Start order among plugins (lower first); stop is reversed     |
   //+---------------------------------------------------------------+
   virtual int getPriority() {
      return FX_PLUGIN_DEFAULT_PRIORITY;
   }

   //+---------------------------------------------------------------+
   //| Gives the plugin the services it works with                   |
   //+---------------------------------------------------------------+
   void bind(EventBus* _bus, SettingsService* _settings) {
      bus = _bus;
      settings = _settings;
   }

   //+---------------------------------------------------------------+
   //| Reads its settings and subscribes its hooks                   |
   //+---------------------------------------------------------------+
   virtual void initialize() = 0;

   //+---------------------------------------------------------------+
   //| Releases what the plugin created; listeners belong to the bus |
   //+---------------------------------------------------------------+
   virtual void destroy(int reason) {}
};
