//+------------------------------------------------------------------+
//|                                               plugin-factory.mqh |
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

#include <vladefix/fx-api/plugin-api/plugin.mqh>

//+------------------------------------------------------------------+
//+ Knows one plugin type: tells whether it is enabled and creates it|
//+                                                                  |
//+ A plugin is OFF unless "module.<type>.enabled" is true: being    |
//+  compiled into the program is not enough to turn it on.          |
//+------------------------------------------------------------------+
class PluginFactory : public Component {

protected:
   string type;

public:
   PluginFactory(string _type) {
      type = _type;
   };
   ~PluginFactory() {};

   //+---------------------------------------------------------------+
   //| Catalog type of the plugins this factory creates              |
   //+---------------------------------------------------------------+
   string getType() {
      return type;
   }

   virtual string getName() {
      return type + "-factory";
   }

   //+---------------------------------------------------------------+
   //| True if settings turn the plugin on                           |
   //+---------------------------------------------------------------+
   virtual bool enabled(SettingsService* settings) {
      return settings.getBoolValue("module." + type + ".enabled", false);
   }

   //+---------------------------------------------------------------+
   //| Creates a new plugin instance (owned by the caller)           |
   //+---------------------------------------------------------------+
   virtual Plugin* create() = 0;
};
