//+------------------------------------------------------------------+
//|                                                     Metadata.mqh |
//|                                Copyright 2018, Vladefix Software |
//|                                         https://www.vladefix.biz |
//+------------------------------------------------------------------+
//+ This file is part of Vladefix's fx-api framework                 |
//+                                                                  |
//+ fx-api framework is free software: you can redistribute it and/or|
//+ modify it under the terms of the GNU General Public License as   |
//+ published by the Free Software Foundation, either version 3 of   |
//+ the License, or (at your option) any later version.              |
//+                                                                  |
//+ This program is distributed in the hope that it will be useful,  |
//+ but WITHOUT ANY WARRANTY; without even the implied warranty of   |
//+ MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.             |
//+                                                                  |
//+ See the full license at:                                         |
//+ https://github.com/vladefix/fx-api/blob/main/LICENSE             |
//+                                                                  |
//+------------------------------------------------------------------+
#include "ordered-map.mqh"
#include "value.mqh"

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
class Metadata {

protected:

   OrderedMap<Value>* metadata;

public:
   Metadata();
   ~Metadata();
   
   virtual bool hasNext() {
      return metadata.hasNext();
   }
   
   virtual string next() {
   
      return metadata.next(); 
   } 
   
   virtual string getByIndex(int index){
      
      return metadata.getByIndex(index);
   }  
   
   virtual int size() {
      return metadata.size();
   }
   
   virtual bool keyExists(string key){
   
      return metadata.find(key) >= 0;
   }
   
   virtual void set(string key, string value){

      metadata.put(key, new Value(value));
   }

   virtual void set(string key, int value){
   
      metadata.put(key, new Value(value));
   }
   
   virtual void set(string key, long value){
   
      metadata.put(key, new Value(value));
   }
   
   virtual void set(string key, double value){
   
      metadata.put(key, new Value(value));
   }
   
   virtual void set(string key, bool value){
   
      metadata.put(key, new Value(value));
   }

   virtual void set(string key, datetime value){
   
      metadata.put(key, new Value(value));
   }

   virtual string getValue(string key){
      
      return getValue(key, ""); 
   }
   
   virtual string getValue(string key, string defaultVal){
   
      Value* val = metadata.get(key);
      
      if(val != NULL && CheckPointer(val) != POINTER_INVALID){
         return val.value();
      }
      
      return defaultVal;
   }
   
   virtual int getIntValue(string key){
      return getIntValue(key, 0); 
   }
   
   virtual int getIntValue(string key, int defaultVal){

      Value* val = metadata.get(key);
      
      if(val == NULL || CheckPointer(val) == POINTER_INVALID)
         return defaultVal;
      
      return val.intValue();
   }
   
   virtual long getLongValue(string key){
      return getLongValue(key, 0); 
   }
   
   virtual long getLongValue(string key, long defaultVal){

      Value* val = metadata.get(key);
      
      if(val == NULL || CheckPointer(val) == POINTER_INVALID)
         return defaultVal;
      
      return val.longValue();
   }

   virtual double getDoubleValue(string key){
      return getDoubleValue(key, 0);
   }
   
   virtual double getDoubleValue(string key, double defaultVal){

      Value* val = metadata.get(key);
      
      if(val == NULL || CheckPointer(val) == POINTER_INVALID)
         return defaultVal;
      
      return val.doubleValue();
   }
   
   virtual bool getBoolValue(string key){
      return getBoolValue(key, false);
   }
   
   virtual bool getBoolValue(string key, bool defaultVal){
   
      Value* val = metadata.get(key);
      
      if(val == NULL || CheckPointer(val) == POINTER_INVALID)
         return defaultVal;
      
      return val.boolValue();
   }
   
   virtual datetime getDatetimeValue(string key){
   
      Value* val = metadata.get(key);
      
      if(val == NULL || CheckPointer(val) == POINTER_INVALID)
         return NULL;
         
      return val.dateTimeValue();
      
   }
   
   virtual void put(string key, Value* value){
      metadata.put(key, value);
   }
   
   virtual void copyTo(Metadata* &dest){
   
      while(metadata.hasNext()){
      
         string key = metadata.next();
         Value* val = metadata.get(key);
         
         dest.put(key, val);
      }
   }
   
   virtual void remove(string key) {
      // the map hands the removed value back: Metadata owns its values, so it deletes it
      Value* removed = metadata.remove(key);
      if(CheckPointer(removed) == POINTER_DYNAMIC)
         delete removed;
   }
   
   virtual OrderedMap<Value>* getData(){
      
      return metadata;
   }
   
};
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
Metadata::Metadata() {

   metadata = new OrderedMap<Value>();
}
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
Metadata::~Metadata() {

   delete metadata;
}
//+------------------------------------------------------------------+
