//+------------------------------------------------------------------+
//|                                     console-appender-factory.mqh |
//|                                         Copyright 2023, Vladefix |
//|                                         https://www.vladefix.biz |
//+------------------------------------------------------------------+
#property copyright "Copyright 2023, Vladefix"
#property link      "https://www.vladefix.biz"
#property version   "1.00"
#property strict

#include "appender-factory.mqh"
#include  "console-apender.mqh"

class ConsoleAppenderFactory : public AppenderFactory  {

private:

public:
   ConsoleAppenderFactory();
   ~ConsoleAppenderFactory();
   
   virtual Appender* newAppender(int, string);

};
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
ConsoleAppenderFactory::ConsoleAppenderFactory() : AppenderFactory () {

}
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
ConsoleAppenderFactory::~ConsoleAppenderFactory() {

}
//+------------------------------------------------------------------+

Appender* ConsoleAppenderFactory::newAppender(int level, string logger){
   return new ConsoleApender(level, logger);
}
