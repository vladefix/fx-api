//+------------------------------------------------------------------+
//|                                             default-appender.mqh |
//|                                         Copyright 2023, Vladefix |
//|                                         https://www.vladefix.biz |
//+------------------------------------------------------------------+
#property copyright "Copyright 2023, Vladefix"
#property link      "https://www.vladefix.biz"
#property version   "1.00"
#property strict

#include "appender.mqh"
// add custom formatting to handle currency num of digit 
class AbstractAppender : public Appender {

private:

protected: 

   int level;
   string name;
   
   virtual void append(string file, int line, string function, string levelLabel, string message) = 0;
   
//   virtual void append(string file, int line, string function, string levelLabel, string message, Value* arg1, Value* arg2, Value* arg3, Value* arg4, Value* arg5){
    virtual void append(string file, int line, string function, string levelLabel, string message, string arg1, string arg2, string arg3, string arg4, string arg5){

      string parsed = message;
      
      if(arg5 != NULL)
         parsed = StringFormat(message, arg1, arg2, arg3, arg4, arg5);
         
      else if(arg4 != NULL)
         parsed = StringFormat(message, arg1, arg2, arg3, arg4);
         
      else if(arg3 != NULL)
         parsed = StringFormat(message, arg1, arg2, arg3);
         
      else if(arg2 != NULL)
         parsed = StringFormat(message, arg1, arg2);
         
      else if(arg1 != NULL)
         parsed = StringFormat(message, arg1);

      append(file, line, function, levelLabel, parsed);
   }

public:
   AbstractAppender(int, string);
   ~AbstractAppender();

   virtual void trace(string file, int line, string function, string message, string arg1, string arg2, string arg3, string arg4, string arg5){
      
      // trace(file, line, function, message, arg1, arg2, arg3, arg4, arg5);
      if(level < LOGLEVEL_TRACE)
         return;
         
      append(file, line, function, "TRACE", message, arg1, arg2, arg3, arg4, arg5);
   }
   
   virtual void trace(string file, int line, string function, string message, string arg1, string arg2, string arg3, string arg4){
   
      trace(file, line, function, message, arg1, arg2, arg3, arg4, NULL);
   }
   
   virtual void trace(string file, int line, string function, string message, string arg1, string arg2, string arg3){
      
      trace(file, line, function, message, arg1, arg2, arg3, NULL, NULL);
   }
   
   virtual void trace(string file, int line, string function, string message, string arg1, string arg2){
      
      trace(file, line, function, message, arg1, arg2, NULL, NULL, NULL);
   }
   
   virtual void trace(string file, int line, string function, string message, string arg1){
      
      trace(file, line, function, message, arg1, NULL, NULL, NULL, NULL);
   }
   
//   virtual void trace(string file, int line, string function, string message, Value* arg1, Value* arg2, Value* arg3, Value* arg4, Value* arg5){
//      
//      if(level < LOGLEVEL_TRACE)
//         return;
//         
//         append(file, line, function, "TRACE", message, arg1, arg2, arg3, arg4, arg5);
//   }
//   
//   virtual void trace(string file, int line, string function, string message, Value* arg1, Value* arg2, Value* arg3, Value* arg4){
//      trace(file, line, function, message, arg1, arg2, arg3, arg4, NULL);
//   }
//   
//   virtual void trace(string file, int line, string function, string message, Value* arg1, Value* arg2, Value* arg3){
//      trace(file, line, function, message, arg1, arg2, arg3, NULL, NULL);
//   }
//   
//   virtual void trace(string file, int line, string function, string message, Value* arg1, Value* arg2){
//      trace(file, line, function, message, arg1, arg2, NULL, NULL, NULL);
//   }
//   
//   virtual void trace(string file, int line, string function, string message, Value* arg1){
//      trace(file, line, function, message, arg1, NULL, NULL, NULL, NULL);
//   }
   
   virtual void trace(string file, int line, string function, string message){
   
      trace(file, line, function, message, NULL, NULL, NULL, NULL, NULL);
   }
   
   virtual void debug(string file, int line, string function, string message, string arg1, string arg2, string arg3, string arg4, string arg5){
   
      // debug(file, line, function, message, arg1, arg2, arg3, arg4, arg5);
	  
      if(level < LOGLEVEL_DEBUG)
         return;
         
      append(file, line, function, "DEBUG", message, arg1, arg2, arg3, arg4, arg5);
   }
   
   virtual void debug(string file, int line, string function, string message, string arg1, string arg2, string arg3, string arg4){
   
      debug(file, line, function, message, arg1, arg2, arg3, arg4, NULL);
   }
   
   virtual void debug(string file, int line, string function, string message, string arg1, string arg2, string arg3){
   
      debug(file, line, function, message, arg1, arg2, arg3, NULL, NULL);
   }
   
   virtual void debug(string file, int line, string function, string message, string arg1, string arg2){
   
      debug(file, line, function, message, arg1, arg2, NULL, NULL, NULL);
   }
   
   virtual void debug(string file, int line, string function, string message, string arg1){
   
      debug(file, line, function, message, arg1, NULL, NULL, NULL, NULL);
   }
   
//   virtual void debug(string file, int line, string function, string message, Value* arg1, Value* arg2, Value* arg3, Value* arg4, Value* arg5){
//   
//      if(level < LOGLEVEL_DEBUG)
//         return;
//         
//      append(file, line, function, "DEBUG", message, arg1, arg2, arg3, arg4, arg5);
//   }
//   
//   virtual void debug(string file, int line, string function, string message, Value* arg1, Value* arg2, Value* arg3, Value* arg4){
//   
//      debug(file, line, function, message, arg1, arg2, arg3, arg4, NULL);
//   }
//   
//   virtual void debug(string file, int line, string function, string message, Value* arg1, Value* arg2, Value* arg3){
//   
//      debug(file, line, function, message, arg1, arg2, arg3, NULL, NULL);
//   }
//   
//   virtual void debug(string file, int line, string function, string message, Value* arg1, Value* arg2){
//   
//      debug(file, line, function, message, arg1, arg2, NULL, NULL, NULL);
//   }
//   
//   virtual void debug(string file, int line, string function, string message, Value* arg1){
//      
//      debug(file, line, function, message, arg1, NULL, NULL, NULL, NULL);
//   }
   
   virtual void debug(string file, int line, string function, string message){
   
      debug(file, line, function, message, NULL, NULL, NULL, NULL, NULL);
   }
   
   virtual void info(string file, int line, string function, string message, string arg1, string arg2, string arg3, string arg4, string arg5){
      
      // info(file, line, function, message, arg1, arg2, arg3, arg4, arg5);

      if(level < LOGLEVEL_INFO)
         return;

      append(file, line, function, "INFO", message, arg1, arg2, arg3, arg4, arg5);
   }
   
   virtual void info(string file, int line, string function, string message, string arg1, string arg2, string arg3, string arg4){
   
      info(file, line, function, message, arg1, arg2, arg3, arg4, NULL);
   }
   
   virtual void info(string file, int line, string function, string message, string arg1, string arg2, string arg3){
      
      info(file, line, function, message, arg1, arg2, arg3, NULL, NULL);
   }
   
   virtual void info(string file, int line, string function, string message, string arg1, string arg2){
   
      info(file, line, function, message, arg1, arg2, NULL, NULL, NULL);
   }
   
   virtual void info(string file, int line, string function, string message, string arg1){

      info(file, line, function, message, arg1, NULL, NULL, NULL, NULL);
   }
   
//   virtual void info(string file, int line, string function, string message, Value* arg1, Value* arg2, Value* arg3, Value* arg4, Value* arg5){
//   
//      if(level < LOGLEVEL_INFO)
//         return;
//
//      append(file, line, function, "INFO", message, arg1, arg2, arg3, arg4, arg5);
//   }
//   
//   virtual void info(string file, int line, string function, string message, Value* arg1, Value* arg2, Value* arg3, Value* arg4){
//   
//      info(file, line, function, message, arg1, arg2, arg3, arg4, NULL);
//   }
//   
//   virtual void info(string file, int line, string function, string message, Value* arg1, Value* arg2, Value* arg3){
//   
//      info(file, line, function, message, arg1, arg2, arg3, NULL, NULL);
//   }
//   
//   virtual void info(string file, int line, string function, string message, Value* arg1, Value* arg2){
//      info(file, line, function, message, arg1, arg2, NULL, NULL, NULL);
//   }
//   
//   virtual void info(string file, int line, string function, string message, Value* arg1){
//   
//      info(file, line, function, message, arg1, NULL, NULL, NULL, NULL);
//   }
   
   virtual void info(string file, int line, string function, string message){
   
      info(file, line, function, message, NULL, NULL, NULL, NULL, NULL);
   }
   
   virtual void warn(string file, int line, string function, string message, string arg1, string arg2, string arg3, string arg4, string arg5){
   
      // warn(file, line, function, message, arg1, arg2, arg3, arg4, arg5);
      if(level < LOGLEVEL_WARNING)
         return;
         
      append(file, line, function, "WARN", message, arg1, arg2, arg3, arg4, arg5);
   }
   
   virtual void warn(string file, int line, string function, string message, string arg1, string arg2, string arg3, string arg4){
      
      warn(file, line, function, message, arg1, arg2, arg3, arg4, NULL);
   }
   
   virtual void warn(string file, int line, string function, string message, string arg1, string arg2, string arg3){
      
      warn(file, line, function, message, arg1, arg2, arg3, NULL, NULL);
   }
   
   virtual void warn(string file, int line, string function, string message, string arg1, string arg2){
   
      warn(file, line, function, message, arg1, arg2, NULL, NULL, NULL);
   }
   
   virtual void warn(string file, int line, string function, string message, string arg1){
      
      warn(file, line, function, message, arg1, NULL, NULL, NULL, NULL);
   }
   
//   virtual void warn(string file, int line, string function, string message, Value* arg1, Value* arg2, Value* arg3, Value* arg4, Value* arg5){
//   
//      if(level < LOGLEVEL_WARNING)
//         return;
//         
//      append(file, line, function, "WARN", message, arg1, arg2, arg3, arg4, arg5);
//   }
//   
//   virtual void warn(string file, int line, string function, string message, Value* arg1, Value* arg2, Value* arg3, Value* arg4){
//      warn(file, line, function, message, arg1, arg2, arg3, arg4, NULL);
//   }
//   
//   virtual void warn(string file, int line, string function, string message, Value* arg1, Value* arg2, Value* arg3){
//   
//      warn(file, line, function, message, arg1, arg2, arg3, NULL, NULL);
//   }
//   
//   virtual void warn(string file, int line, string function, string message, Value* arg1, Value* arg2){
//      
//      warn(file, line, function, message, arg1, arg2, NULL, NULL, NULL);
//   }
//   
//   virtual void warn(string file, int line, string function, string message, Value* arg1){
//   
//      warn(file, line, function, message, arg1, NULL, NULL, NULL, NULL);
//   }   
   
   virtual void warn(string file, int line, string function, string message) {
      warn(file, line, function, message, NULL, NULL, NULL, NULL, NULL);
   }
   
   virtual void error(string file, int line, string function, string message, string arg1, string arg2, string arg3, string arg4, string arg5){
   
      // error(file, line, function, message, arg1, arg2, arg3, arg4, arg5);
	  
      if(level < LOGLEVEL_ERROR)
         return;
         
      append(file, line, function, "ERROR", message, arg1, arg2, arg3, arg4, arg5);
   }
   
   virtual void error(string file, int line, string function, string message, string arg1, string arg2, string arg3, string arg4){
   
      error(file, line, function, message, arg1, arg2, arg3, arg4, NULL);
   }
   
   virtual void error(string file, int line, string function, string message, string arg1, string arg2, string arg3){
   
      error(file, line, function, message, arg1, arg2, arg3, NULL, NULL);
   }
   
   virtual void error(string file, int line, string function, string message, string arg1, string arg2){
   
      error(file, line, function, message, arg1, arg2, NULL, NULL, NULL);
   }
   
   virtual void error(string file, int line, string function, string message, string arg1){
      
      error(file, line, function, message, arg1, NULL, NULL, NULL, NULL);
   }
   
//   virtual void error(string file, int line, string function, string message, Value* arg1, Value* arg2, Value* arg3, Value* arg4, Value* arg5){
//   
//      if(level < LOGLEVEL_ERROR)
//         return;
//         
//      append(file, line, function, "ERROR", message, arg1, arg2, arg3, arg4, arg5);
//   }
//   
//   virtual void error(string file, int line, string function, string message, Value* arg1, Value* arg2, Value* arg3, Value* arg4){
//      error(file, line, function, message, arg1, arg2, arg3, arg4, NULL);
//   }
//   
//   virtual void error(string file, int line, string function, string message, Value* arg1, Value* arg2, Value* arg3){
//   
//      error(file, line, function, message, arg1, arg2, arg3, NULL, NULL);
//   }
//   
//   virtual void error(string file, int line, string function, string message, Value* arg1, Value* arg2){
//   
//      error(file, line, function, message, arg1, arg2, NULL, NULL, NULL);
//   }
//   
//   virtual void error(string file, int line, string function, string message, Value* arg1){
//   
//      error(file, line, function, message, arg1, NULL, NULL, NULL, NULL);
//   }
   
   virtual void error(string file, int line, string function, string message){
      error(file, line, function, message, NULL, NULL, NULL, NULL, NULL);
   }
   
   virtual void setLevel(int _level){
      level = _level;
   }
   
   virtual bool isErrorEnabled(){
      return level >= LOGLEVEL_ERROR;
   }
   
   virtual bool isWarnEnabled(){
      return level >= LOGLEVEL_WARNING;
   }

   virtual bool isInfoEnabled(){
      return level >= LOGLEVEL_INFO;
   }

   virtual bool isDebugEnabled(){
      return level >= LOGLEVEL_DEBUG;
   }
   
   virtual bool isTraceEnabled(){
      return level >= LOGLEVEL_TRACE;
   }

};
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
AbstractAppender::AbstractAppender(int _level, string _name) : Appender () {
   level = _level;
   name = _name;
}
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
AbstractAppender::~AbstractAppender() {

}
//+------------------------------------------------------------------+
