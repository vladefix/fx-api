//+------------------------------------------------------------------+
//|                                              console-apender.mqh |
//|                                         Copyright 2023, Vladefix |
//|                                         https://www.vladefix.biz |
//+------------------------------------------------------------------+
#property copyright "Copyright 2023, Vladefix"
#property link      "https://www.vladefix.biz"
#property version   "1.00"
#property strict

#include "abstract-appender.mqh"

class ConsoleApender : public AbstractAppender {

private:

protected: 

   virtual void append(string file, int line, string function, string levelLabel, string message){
      PrintFormat("%s:%d:%s [%s][%s]: %s \r\n", file, line, function, name, levelLabel, message);
   }

public:
   ConsoleApender(int, string);
   ~ConsoleApender();

};
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
ConsoleApender::ConsoleApender(int _level, string _name) : AbstractAppender(_level, _name) {

}
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
ConsoleApender::~ConsoleApender() {
  
}
//+------------------------------------------------------------------+
