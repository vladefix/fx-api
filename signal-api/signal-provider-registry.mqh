//+------------------------------------------------------------------+
//|                                     signal-provider-registry.mqh |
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
//+ Creates the providers of one catalog type.                       |
//+------------------------------------------------------------------+
class SignalProviderFactory : public Component {

protected:
   string type;

public:
   SignalProviderFactory(string _type) {
      type = _type;
   };
   ~SignalProviderFactory() {};

   string getType() {
      return type;
   }

   virtual string getName() {
      return type + "-factory";
   }

   //+---------------------------------------------------------------+
   //| New provider for the input with this id (owned by the caller) |
   //+---------------------------------------------------------------+
   virtual SignalProvider* create(string id) = 0;
};

//+------------------------------------------------------------------+
//+ Where signal inputs come from.                                   |
//+                                                                  |
//+  register(factory)  a provider type compiled into the program    |
//+  create(type, id)   a provider of that type for an input of the  |
//+                     config, bound to the settings                |
//+  offer(provider)    a provider made by an active module          |
//+                     ("fromModule" inputs), under its id          |
//+  take(id)           hands an offered provider over to the caller |
//+                                                                  |
//+ Owns factories and the offered providers not taken yet.          |
//+------------------------------------------------------------------+
class SignalProviderRegistry : public Component {

private:
   SignalProviderFactory* factories[];
   SignalProvider* offered[];

   int findOffered(string id) {
      int n = ArraySize(offered);
      for(int i = 0; i < n; i++) {
         if(offered[i] != NULL && offered[i].getId() == id)
            return i;
      }
      return -1;
   }

public:
   SignalProviderRegistry() {};

   ~SignalProviderRegistry() {
      int n = ArraySize(factories);
      for(int i = 0; i < n; i++) {
         if(CheckPointer(factories[i]) == POINTER_DYNAMIC)
            delete factories[i];
      }
      ArrayFree(factories);
      n = ArraySize(offered);
      for(int i = 0; i < n; i++) {
         if(CheckPointer(offered[i]) == POINTER_DYNAMIC) {
            offered[i].destroy();
            delete offered[i];
         }
      }
      ArrayFree(offered);
   };

   virtual string getName() {
      return "signal-provider-registry";
   }

   //+---------------------------------------------------------------+
   //| Adds a provider type; a duplicate type is rejected and deleted|
   //+---------------------------------------------------------------+
   bool register(SignalProviderFactory* factory) {
      if(factory == NULL || CheckPointer(factory) == POINTER_INVALID)
         return false;
      if(isRegistered(factory.getType())) {
         PrintFormat("%s: signal type '%s' already registered", __FUNCTION__, factory.getType());
         delete factory;
         return false;
      }
      int n = ArraySize(factories);
      ArrayResize(factories, n + 1);
      factories[n] = factory;
      return true;
   }

   bool isRegistered(string type) {
      int n = ArraySize(factories);
      for(int i = 0; i < n; i++) {
         if(factories[i].getType() == type)
            return true;
      }
      return false;
   }

   //+---------------------------------------------------------------+
   //| New initialized provider, or NULL if the type is unknown or   |
   //|  initialize() failed                                          |
   //+---------------------------------------------------------------+
   SignalProvider* create(string type, string id, SettingsService* settings) {
      int n = ArraySize(factories);
      for(int i = 0; i < n; i++) {
         if(factories[i].getType() != type)
            continue;
         SignalProvider* provider = factories[i].create(id);
         if(provider == NULL)
            return NULL;
         provider.bind(settings);
         if(! provider.initialize()) {
            PrintFormat("%s: input '%s' of type '%s' cannot start", __FUNCTION__, id, type);
            provider.destroy();
            delete provider;
            return NULL;
         }
         return provider;
      }
      PrintFormat("%s: unknown signal type '%s'", __FUNCTION__, type);
      return NULL;
   }

   //+---------------------------------------------------------------+
   //| A module offers its provider; one with the same id is rejected|
   //+---------------------------------------------------------------+
   bool offer(SignalProvider* provider) {
      if(provider == NULL || CheckPointer(provider) == POINTER_INVALID)
         return false;
      if(findOffered(provider.getId()) >= 0) {
         PrintFormat("%s: signal input '%s' already offered", __FUNCTION__, provider.getId());
         delete provider;
         return false;
      }
      int n = ArraySize(offered);
      ArrayResize(offered, n + 1);
      offered[n] = provider;
      return true;
   }

   //+---------------------------------------------------------------+
   //| Hands an offered provider over (the caller owns it), or NULL  |
   //+---------------------------------------------------------------+
   SignalProvider* take(string id) {
      int index = findOffered(id);
      if(index < 0)
         return NULL;
      SignalProvider* provider = offered[index];
      int n = ArraySize(offered);
      for(int i = index; i < n - 1; i++)
         offered[i] = offered[i + 1];
      ArrayResize(offered, n - 1);
      return provider;
   }
};
