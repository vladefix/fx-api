//+------------------------------------------------------------------+
//|                                                        Value.mqh |
//|                                Copyright 2025, Vladefix Software |
//|                                         https://www.vladefix.biz |
//+------------------------------------------------------------------+
//+                                                                  |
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
#property copyright "Copyright 2025, Vladefix Software"
#property link      "https://www.vladefix.biz"
#property version   "1.00"
#property strict

enum ValueType {
   VALUE_TYPE_STRING,
   VALUE_TYPE_INTEGER,
   VALUE_TYPE_LONG,
   VALUE_TYPE_DOUBLE,
   VALUE_TYPE_BOOLEAN,
   VALUE_TYPE_DATETIME
};

struct ValueHolder {

   ValueType type;
   string name;
   string stringValue;
   int intValue;
   long longValue;
   double doubleValue;
   bool boolValue;
   datetime dateValue;
};

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
class Value {

protected:

   string stringVal;
   int intVal;
   long longVal;
   double doubleVal; 
   bool boolVal;
   datetime dateValue;
   
   ValueType valType;
   
   Value(string, int, double, bool, datetime);
public:
   Value(string);
   Value(int);
   Value(long);
   Value(double);
   Value(bool);
   Value(datetime);
   ~Value();

   string value(){
      return stringVal;
   }
   
   int intValue(){
      return intVal; 
   }
   
   long longValue(){
      return longVal; 
   }
   
   double doubleValue(){
      return doubleVal;
   }
   
   bool boolValue(){
      return boolVal;
   }
   
   datetime dateTimeValue(){
      return dateValue;
   }
   
   ValueType getType(){
      return valType;
   }
   
   Value* clone(){
      
      return new Value(stringVal, intVal, doubleVal, boolVal, dateValue);
   }
};
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
Value::Value(string _stringVal) { stringVal = _stringVal; valType = VALUE_TYPE_STRING; }
Value::Value(int _intVal) { intVal = _intVal; valType = VALUE_TYPE_INTEGER; }
Value::Value(long _longVal) { longVal = _longVal; valType = VALUE_TYPE_INTEGER; }
Value::Value(double _doubleVal) { doubleVal = _doubleVal; valType = VALUE_TYPE_DOUBLE; }
Value::Value(bool _boolVal) { boolVal = _boolVal; valType = VALUE_TYPE_BOOLEAN; }
Value::Value(datetime _dateValue) { dateValue = _dateValue; valType = VALUE_TYPE_DATETIME; }
Value::Value(string __stringVal, int __intVal, double __doubleVal, bool __boolVal, datetime __dateValue){
   
   stringVal = __stringVal;
   intVal = __intVal;
   doubleVal = __doubleVal;
   boolVal = __boolVal;
   dateValue = __dateValue;
}
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
Value::~Value() {

}
//+------------------------------------------------------------------+

template <typename Type>
class TValue : public Value {

   Type value;
public :
   TValue(Type _value) {
      value = _value;
   }
   
   Type getValue(){
      return value;
   }
};