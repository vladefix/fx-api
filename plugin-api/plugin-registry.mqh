//+------------------------------------------------------------------+
//|                                              plugin-registry.mqh |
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

#include <vladefix/fx-api/plugin-api/plugin-factory.mqh>
#include <vladefix/fx-api/core-api/ordered-map.mqh>
#include <vladefix/fx-api/core-api/priority-key.mqh>

//+------------------------------------------------------------------+
//+ Knows every plugin type compiled into the program and runs the   |
//+  ones that settings turn on.                                     |
//+                                                                  |
//+  register(factory)  once per type; the registry owns factories   |
//+  start(bus, settings)  creates enabled plugins, starts them in   |
//+                        priority order, returns how many started  |
//+  stop(reason)       destroys them in reverse order               |
//+                                                                  |
//+ Factories are keyed by type; running plugins by                  |
//+  "<priority>-<type>", so equal priorities start in type order.   |
//+------------------------------------------------------------------+
class PluginRegistry : public Component {

private:
   OrderedMap<PluginFactory>* factories;
   OrderedMap<Plugin>* plugins;

   string typeKey(string type) {
      string key = type;
      StringToLower(key);
      return key;
   }

   Plugin* pluginAt(int index) {
      return plugins.get(plugins.getByIndex(index));
   }

public:
   PluginRegistry() {
      factories = new OrderedMap<PluginFactory>();
      plugins = new OrderedMap<Plugin>();
   };

   ~PluginRegistry() {
      stop(0);
      delete plugins;
      delete factories;
   };

   virtual string getName() {
      return "plugin-registry";
   }

   //+---------------------------------------------------------------+
   //| Adds a plugin type; a second factory for the same type is     |
   //|  rejected and deleted. Returns true if registered.            |
   //+---------------------------------------------------------------+
   bool register(PluginFactory* factory) {
      if(factory == NULL || CheckPointer(factory) == POINTER_INVALID)
         return false;
      if(isRegistered(factory.getType())) {
         PrintFormat("%s: plugin type '%s' already registered", __FUNCTION__, factory.getType());
         delete factory;
         return false;
      }
      factories.put(typeKey(factory.getType()), factory);
      return true;
   }

   bool isRegistered(string type) {
      return factories.find(typeKey(type)) >= 0;
   }

   //+---------------------------------------------------------------+
   //| Creates and starts every enabled plugin                       |
   //+---------------------------------------------------------------+
   int start(EventBus* bus, SettingsService* settings) {
      stop(0);
      int n = factories.size();
      for(int i = 0; i < n; i++) {
         PluginFactory* factory = factories.get(factories.getByIndex(i));
         if(! factory.enabled(settings))
            continue;
         Plugin* plugin = factory.create();
         if(plugin == NULL || CheckPointer(plugin) == POINTER_INVALID)
            continue;
         plugin.bind(bus, settings);
         plugins.put(PriorityKey(plugin.getPriority(), plugin.getType()), plugin);
      }
      int started = plugins.size();
      for(int i = 0; i < started; i++) {
         Plugin* plugin = pluginAt(i);
         PrintFormat("Starting plugin '%s'", plugin.getName());
         plugin.initialize();
      }
      return started;
   }

   //+---------------------------------------------------------------+
   //| Destroys running plugins, last started first                  |
   //+---------------------------------------------------------------+
   void stop(int reason) {
      for(int i = plugins.size() - 1; i >= 0; i--)
         pluginAt(i).destroy(reason);
      delete plugins;
      plugins = new OrderedMap<Plugin>();
   }

   //+---------------------------------------------------------------+
   //| True if a plugin of this type is running                      |
   //+---------------------------------------------------------------+
   bool isActive(string type) {
      int n = plugins.size();
      for(int i = 0; i < n; i++) {
         if(pluginAt(i).getType() == type)
            return true;
      }
      return false;
   }

   int countActive() {
      return plugins.size();
   }
};
