//+------------------------------------------------------------------+
//|                                             appender-factory.mqh |
//|                                         Copyright 2023, Vladefix |
//|                                         https://www.vladefix.biz |
//+------------------------------------------------------------------+
#property copyright "Copyright 2023, Vladefix"
#property link      "https://www.vladefix.biz"
#property version   "1.00"
#property strict

#include "appender.mqh"

class AppenderFactory {

private:

public:
   AppenderFactory();
   ~AppenderFactory();
   
   virtual Appender* newAppender(int, string) = NULL;

};
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
AppenderFactory::AppenderFactory() {

}
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
AppenderFactory::~AppenderFactory() {

}
//+------------------------------------------------------------------+
