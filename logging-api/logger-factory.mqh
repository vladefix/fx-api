//+------------------------------------------------------------------+
//|                                               logger-factory.mqh |
//|                                         Copyright 2023, Vladefix |
//|                                         https://www.vladefix.biz |
//+------------------------------------------------------------------+
#property copyright "Copyright 2023, Vladefix"
#property link      "https://www.vladefix.biz"
#property version   "1.00"
#property strict

#include "appender.mqh"
#include "appender-factory.mqh"
#include "console-appender-factory.mqh"

#include <vladefix/fx-api/core-api/ordered-map.mqh>

class LoggerFactory {

private:

   static LoggerFactory* instance;

   LoggerFactory();
   
   int globalLevel;
   
   OrderedMap<Value>* levels;
   OrderedMap<Appender>* loggers;
   OrderedMap<AppenderFactory>* factories;

public:
   
   ~LoggerFactory();
   
   void set(int level){
      globalLevel = level;
   }
   
   void set(string loggerId, int level){
   
      // verify if the logger is already set in memory
      Appender* logger = getLogger(loggerId); // loggers.get(loggerId);
      
      if(CheckPointer(logger) != POINTER_INVALID && logger != NULL){
         logger.setLevel(level);
      }
   
      levels.put(loggerId, new Value(level));
   }
   
   static Appender* getLogger(string loggerId, string type = "default"){
   
      LoggerFactory* loggerFactory = getInstance();
   
      Appender* logger = loggerFactory.loggers.get(loggerId);
      // TODO verify if type match and then create a grouped appender wich can hold multiple appenders
      if(CheckPointer(logger) != POINTER_INVALID && logger != NULL)
         return logger;
         
      AppenderFactory* appenderFactory = loggerFactory.factories.get(type);
      
//      if(appenderFactory == NULL || CheckPointer(appenderFactory) == POINTER_INVALID)
//         appenderFactory = factories.get(type);

      while(loggerFactory.levels.hasNext()){
      
         string prefix = loggerFactory.levels.next();

         if(StringFind(loggerId, prefix) == 0){

            logger = appenderFactory.newAppender(loggerFactory.levels.get(prefix).intValue(), loggerId); //  new Appender(loggerFactory.levels.get(prefix).intValue(), loggerId);
            loggerFactory.loggers.put(loggerId, logger);
            break;
         }
      }
      
      if(CheckPointer(logger) != POINTER_INVALID && logger != NULL)
         return logger;
         
       logger = appenderFactory.newAppender(loggerFactory.globalLevel, loggerId);
       loggerFactory.loggers.put(loggerId, logger);
       return logger; 
   }
   
   static LoggerFactory* getInstance(){
   
      if(CheckPointer(instance) == POINTER_INVALID || instance == NULL)
         instance = new LoggerFactory();
         
      return instance;
   }

};
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
LoggerFactory::LoggerFactory() {

   globalLevel = LOGLEVEL_INFO; 

   levels = new OrderedMap<Value>();
   loggers = new OrderedMap<Appender>();
   factories = new OrderedMap<AppenderFactory>();
   
   factories.put("default", new ConsoleAppenderFactory());
}
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
LoggerFactory::~LoggerFactory() {
   delete levels;
   delete loggers;
   delete factories;
}
//+------------------------------------------------------------------+
LoggerFactory* LoggerFactory::instance = NULL; 