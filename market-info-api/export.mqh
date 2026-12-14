//+------------------------------------------------------------------+
//|                                                       export.mqh |
//|                                         Copyright 2025, Vladefix |
//|                                         https://www.vladefix.biz |
//+------------------------------------------------------------------+
#property copyright "Copyright 2025, Vladefix"
#property link      "https://www.vladefix.biz"
#property strict

#include <vladefix/fx-api/market-info-api/market-info-service-factory.mqh>

MarketInfoService* MarketInfoServiceInstance =  MarketInfoServiceFactory::get();

//+---------------------------------------------------------------+
//| The name of the current chart symbol                          |
//+---------------------------------------------------------------+
string GetSymbol() {
   return MarketInfoServiceInstance.getSymbol();
}

//+---------------------------------------------------------------+
//| The latest known seller's price (ask price)                   |
//| for the current symbol                                        |
//+---------------------------------------------------------------+
double GetAskPrice() {
   return MarketInfoServiceInstance.getAskPrice();
}

//+---------------------------------------------------------------+
//| The latest known buyer's price (offer price, bid price)       |
//| for the current symbol                                        |
//+---------------------------------------------------------------+
double GetBidPrice() {
   return MarketInfoServiceInstance.getBidPrice();
}

//+---------------------------------------------------------------+
//| Returns Close price value for the bar of specified symbol     |
//| with shift and timeframe.                                     |
//+---------------------------------------------------------------+
double GetClose(int shift = 0, ENUM_TIMEFRAMES timeframe = PERIOD_CURRENT) {
   return MarketInfoServiceInstance.getClose(shift, timeframe);
}

//+---------------------------------------------------------------+
//| Returns Open price value for the bar of specified symbol      |
//| with shift and timeframe.                                     |
//+---------------------------------------------------------------+
double GetOpen(int shift = 0, ENUM_TIMEFRAMES timeframe = PERIOD_CURRENT) {
   return MarketInfoServiceInstance.getOpen(shift, timeframe);
}

//+---------------------------------------------------------------+
//| Returns High price value for the bar of specified symbol      |
//| with shift and timeframe.                                     |
//+---------------------------------------------------------------+
double GetHigh(int shift = 0, ENUM_TIMEFRAMES timeframe = PERIOD_CURRENT) {
   return MarketInfoServiceInstance.getHigh(shift, timeframe);
}

//+---------------------------------------------------------------+
//| Returns Low price value for the bar of indicated symbol       |
//| with shift and timeframe.                                     |
//+---------------------------------------------------------------+
double GetLow(int shift = 0, ENUM_TIMEFRAMES timeframe = PERIOD_CURRENT) {
   return MarketInfoServiceInstance.getLow(shift, timeframe);
}

//+---------------------------------------------------------------+
//| Returns spread value in points                                |
//+---------------------------------------------------------------+
double GetSpread() {
   return MarketInfoServiceInstance.getSpread();
}

//+---------------------------------------------------------------+
//| Returns minimum permitted amount of a lot                     |
//+---------------------------------------------------------------+
double GetMinVolToPlay() {
   return MarketInfoServiceInstance.getMinVolToPlay();
}

//+---------------------------------------------------------------+
//| Returns maximum permitted amount of a lot                     |
//+---------------------------------------------------------------+
double GetMaxVolToPlay() {
   return MarketInfoServiceInstance.getMaxVolToPlay();
}

//+---------------------------------------------------------------+
//| Lot size in the base currency                                 |
//+---------------------------------------------------------------+
double GetCurrencyLotSize() {
   return MarketInfoServiceInstance.getCurrencyLotSize();
}

//+---------------------------------------------------------------+
//| Step for changing lots                                        |
//+---------------------------------------------------------------+
double GetCurrencyLotStep() {
   return MarketInfoServiceInstance.getCurrencyLotStep();
}

//+---------------------------------------------------------------+
//| Returns normalized amount of volume to play                   |
//| (not greather than max amount not lower of min amount and     |
//| with 0.00 format)                                             |
//+---------------------------------------------------------------+
double NormalizeVolume(double volume) {
   return MarketInfoServiceInstance.normalizeVolume(volume);
}

//+---------------------------------------------------------------+
//| Returns balance value of the current account                  |
//| (the amount of money on the account).                         |
//+---------------------------------------------------------------+
double GetAccountBalance() {
   return MarketInfoServiceInstance.getAccountBalance();
}

//+---------------------------------------------------------------+
//| Stop level in points.                                         |
//+---------------------------------------------------------------+
double GetMinStopLevel() {
   return MarketInfoServiceInstance.getMinStopLevel();
}

//+---------------------------------------------------------------+
//| Order freeze level in points.                                 |
//| If the execution price lies within the range defined by the   |
//| freeze level, the order cannot be modified, cancelled or      |
//| closed                                                        |
//+---------------------------------------------------------------+
double GetFreezeLevel() {
   return MarketInfoServiceInstance.getFreezeLevel();
}

//+---------------------------------------------------------------+
//| Normalize a double according to value of point and pip value  |
//| of the current currency                                       |
//+---------------------------------------------------------------+
double AdaptToCurrency(double subject) {
   return MarketInfoServiceInstance.adaptToCurrency(subject);
}

//+---------------------------------------------------------------+
//| Multiply a double for the value of the volatility for the     |
//| specified period (returned by iATR indicator)                 |
//+---------------------------------------------------------------+
double GetVolatility(int period, double multiplier, ENUM_TIMEFRAMES timeframe = PERIOD_CURRENT) {
   return MarketInfoServiceInstance.getVolatility(period, multiplier, timeframe);
}

//+---------------------------------------------------------------+
//| Count of digits after decimal point in the symbol prices      |
//+---------------------------------------------------------------+
int GetCurrencyDigits() {
   return MarketInfoServiceInstance.getCurrencyDigits();
}

//+---------------------------------------------------------------+
//| Set a custom value of digits after decimal point              |
//+---------------------------------------------------------------+
void SetCurrencyDigits(int customDigits) {
   MarketInfoServiceInstance.setCurrencyDigits(customDigits);
}

//+---------------------------------------------------------------+
//| Point size in the quote currency.                             |
//+---------------------------------------------------------------+
double GetCurrencyPoint() {
   return MarketInfoServiceInstance.getCurrencyPoint();
}

//+---------------------------------------------------------------+
//| Pip value for the currency                                    |
//+---------------------------------------------------------------+
int GetCurrencyPipeVal() {
   return MarketInfoServiceInstance.getCurrencyPipeVal();
}

//+---------------------------------------------------------------+
//| Returns Time value for the bar of specified symbol            |
//| with shift and timeframe                                      |
//+---------------------------------------------------------------+
datetime GetTime(int shift = 0, ENUM_TIMEFRAMES timeframe = PERIOD_CURRENT) {
   return MarketInfoServiceInstance.getTime(shift, timeframe);
}

//+---------------------------------------------------------------+
//| Returns the hour of the last known server time                |
//+---------------------------------------------------------------+
int GetHour() export {
   return MarketInfoServiceInstance.getHour();
}

//+---------------------------------------------------------------+
//| Returns the hour of the specified time.                       |
//+---------------------------------------------------------------+
int GetHour(datetime time) {
   return MarketInfoServiceInstance.getHour(time);
}
   
//+---------------------------------------------------------------+
//| Returns the minute of the last known server time              |
//+---------------------------------------------------------------+
int GetMinute() {
   return MarketInfoServiceInstance.getMinute();
}

//+---------------------------------------------------------------+
//| Returns the minute of the specified time.                     |
//+---------------------------------------------------------------+
int GetMinute(datetime time) {
   return MarketInfoServiceInstance.getMinute(time);
}

//+---------------------------------------------------------------+
//| Returns free margin that remains after the specified order    |
//| has been opened at the current price on the current account.  |
//+---------------------------------------------------------------+
double GetFreeMarginAfterCheck(double volume, int opType, double price = 0.0) export {
   return MarketInfoServiceInstance.getFreeMarginAfterCheck(volume, opType, price);
}

//+---------------------------------------------------------------+
//| Format a double according to the currency format              |
//+---------------------------------------------------------------+   
string DoubleToCurrencyString(double subject) {
   return MarketInfoServiceInstance.doubleToCurrencyString(subject);
}

//+---------------------------------------------------------------+
//| returns true if program is run in strategy tester             |
//+---------------------------------------------------------------+
bool IsTestingMode() {
   return MarketInfoServiceInstance.isTestingMode();
}  

void DestroyMarketInfoLib () {

   delete MarketInfoServiceInstance;
}