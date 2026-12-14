//+------------------------------------------------------------------+
//|                                                     Appender.mqh |
//|                                         Copyright 2023, Vladefix |
//|                                         https://www.vladefix.biz |
//+------------------------------------------------------------------+
#property copyright "Copyright 2023, Vladefix"
#property link      "https://www.vladefix.biz"
#property version   "1.00"
#property strict

#define LOGLEVEL_OFF 0
#define LOGLEVEL_ERROR 1
#define LOGLEVEL_WARNING 2
#define LOGLEVEL_INFO 3
#define LOGLEVEL_DEBUG 4
#define LOGLEVEL_TRACE 5


#include <vladefix/fx-lib/util/value.mqh>

class Appender {
   // TODO create a mechanism wich can prevent spamming 
public:
   Appender();
   ~Appender();

   virtual void trace(string file, int line, string function, string message, string arg1, string arg2, string arg3, string arg4, string arg5) = 0;
   
   virtual void trace(string file, int line, string function, string message, string arg1, string arg2, string arg3, string arg4) = 0;
   
   virtual void trace(string file, int line, string function, string message, string arg1, string arg2, string arg3) = 0;
   
   virtual void trace(string file, int line, string function, string message, string arg1, string arg2) = 0;
   
   virtual void trace(string file, int line, string function, string message, string arg1) = 0;
   
//   virtual void trace(string file, int line, string function, string message, Value* arg1, Value* arg2, Value* arg3, Value* arg4, Value* arg5) = 0;
//   
//   virtual void trace(string file, int line, string function, string message, Value* arg1, Value* arg2, Value* arg3, Value* arg4) = 0;
//   
//   virtual void trace(string file, int line, string function, string message, Value* arg1, Value* arg2, Value* arg3) = 0;
//   
//   virtual void trace(string file, int line, string function, string message, Value* arg1, Value* arg2) = 0;
//   
//   virtual void trace(string file, int line, string function, string message, Value* arg1) = 0;
   
   virtual void trace(string file, int line, string function, string message) = 0;
   
   virtual void debug(string file, int line, string function, string message, string arg1, string arg2, string arg3, string arg4, string arg5) = 0;
   
   virtual void debug(string file, int line, string function, string message, string arg1, string arg2, string arg3, string arg4) = 0;
   
   virtual void debug(string file, int line, string function, string message, string arg1, string arg2, string arg3) = 0;
   
   virtual void debug(string file, int line, string function, string message, string arg1, string arg2) = 0;
   
   virtual void debug(string file, int line, string function, string message, string arg1) = 0;
   
//   virtual void debug(string file, int line, string function, string message, Value* arg1, Value* arg2, Value* arg3, Value* arg4, Value* arg5) = 0;
//   
//   virtual void debug(string file, int line, string function, string message, Value* arg1, Value* arg2, Value* arg3, Value* arg4) = 0;
//   
//   virtual void debug(string file, int line, string function, string message, Value* arg1, Value* arg2, Value* arg3) = 0;
//   
//   virtual void debug(string file, int line, string function, string message, Value* arg1, Value* arg2) = 0;
//   
//   virtual void debug(string file, int line, string function, string message, Value* arg1) = 0;
   
   virtual void debug(string file, int line, string function, string message) = 0;
   
   virtual void info(string file, int line, string function, string message, string arg1, string arg2, string arg3, string arg4, string arg5) = 0;
   
   virtual void info(string file, int line, string function, string message, string arg1, string arg2, string arg3, string arg4) = 0;
   
   virtual void info(string file, int line, string function, string message, string arg1, string arg2, string arg3) = 0;
   
   virtual void info(string file, int line, string function, string message, string arg1, string arg2) = 0;
   
   virtual void info(string file, int line, string function, string message, string arg1) = 0;
   
//   virtual void info(string file, int line, string function, string message, Value* arg1, Value* arg2, Value* arg3, Value* arg4, Value* arg5);
//   
//   virtual void info(string file, int line, string function, string message, Value* arg1, Value* arg2, Value* arg3, Value* arg4) = 0;
//   
//   virtual void info(string file, int line, string function, string message, Value* arg1, Value* arg2, Value* arg3) = 0;
//   
//   virtual void info(string file, int line, string function, string message, Value* arg1, Value* arg2) = 0;
//   
//   virtual void info(string file, int line, string function, string message, Value* arg1) = 0;
   
   virtual void info(string file, int line, string function, string message) = 0;
   
   virtual void warn(string file, int line, string function, string message, string arg1, string arg2, string arg3, string arg4, string arg5) = 0;
   
   virtual void warn(string file, int line, string function, string message, string arg1, string arg2, string arg3, string arg4) = 0;
   
   virtual void warn(string file, int line, string function, string message, string arg1, string arg2, string arg3) = 0;
   
   virtual void warn(string file, int line, string function, string message, string arg1, string arg2) = 0;
   
   virtual void warn(string file, int line, string function, string message, string arg1) = 0;
   
//   virtual void warn(string file, int line, string function, string message, Value* arg1, Value* arg2, Value* arg3, Value* arg4, Value* arg5) = 0;
//   
//   virtual void warn(string file, int line, string function, string message, Value* arg1, Value* arg2, Value* arg3, Value* arg4) = 0;
//   
//   virtual void warn(string file, int line, string function, string message, Value* arg1, Value* arg2, Value* arg3) = 0;
//   
//   virtual void warn(string file, int line, string function, string message, Value* arg1, Value* arg2) = 0;
//   
//   virtual void warn(string file, int line, string function, string message, Value* arg1) = 0;   
   
   virtual void warn(string file, int line, string function, string message)  = 0;
   
   virtual void error(string file, int line, string function, string message, string arg1, string arg2, string arg3, string arg4, string arg5) = 0;
   
   virtual void error(string file, int line, string function, string message, string arg1, string arg2, string arg3, string arg4) = 0;
   
   virtual void error(string file, int line, string function, string message, string arg1, string arg2, string arg3) = 0;
   
   virtual void error(string file, int line, string function, string message, string arg1, string arg2) = 0;
   
   virtual void error(string file, int line, string function, string message, string arg1) = 0;
   
//   virtual void error(string file, int line, string function, string message, Value* arg1, Value* arg2, Value* arg3, Value* arg4, Value* arg5) = 0;
//   
//   virtual void error(string file, int line, string function, string message, Value* arg1, Value* arg2, Value* arg3, Value* arg4) = 0;
//   
//   virtual void error(string file, int line, string function, string message, Value* arg1, Value* arg2, Value* arg3) = 0;
//   
//   virtual void error(string file, int line, string function, string message, Value* arg1, Value* arg2) = 0;
//   
//   virtual void error(string file, int line, string function, string message, Value* arg1) = 0;
   
   virtual void error(string file, int line, string function, string message) = 0;
   
   virtual void setLevel(int _level) = 0;
   
   virtual bool isErrorEnabled() = 0;
   
   virtual bool isWarnEnabled() = 0;

   virtual bool isInfoEnabled() = 0;

   virtual bool isDebugEnabled() = 0;
   
   virtual bool isTraceEnabled() = 0;
};
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
Appender::Appender() {

}
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
Appender::~Appender() {

}
//+------------------------------------------------------------------+
