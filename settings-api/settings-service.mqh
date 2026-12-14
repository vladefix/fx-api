//+------------------------------------------------------------------+
//|                                             settings-service.mqh |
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

//+------------------------------------------------------------------+
//+ Typed key/value store holding the configuration of a program.    |
//+                                                                  |
//+ Keys are dotted strings (e.g. "position.volume",                 |
//+  "module.breakeven.enabled"); values are typed (string, int,     |
//+  long, double, bool, datetime) and read back with a default      |
//+  when the key is missing.                                        |
//+                                                                  |
//+ The service does not know where values come from: inputs, a      |
//+  file or a remote source fill it through set(...).               |
//+------------------------------------------------------------------+
class SettingsService : public Metadata {

public:
   SettingsService() : Metadata() {};
   ~SettingsService() {};

   //+---------------------------------------------------------------+
   //| Name of the service                                           |
   //+---------------------------------------------------------------+
   virtual string getName() {
      return "settings-service";
   }

   //+---------------------------------------------------------------+
   //| True if the key holds a value                                 |
   //+---------------------------------------------------------------+
   virtual bool has(string key) {
      return keyExists(key);
   }
};
