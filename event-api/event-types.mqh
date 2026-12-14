//+------------------------------------------------------------------+
//|                                                  event-types.mqh |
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
#property strict

//+------------------------------------------------------------------+
//+ Standard event types.                                            |
//+                                                                  |
//+ Program lifecycle: sent by the program itself.                   |
//+ Position lifecycle: sent by the trade manager around a trade.    |
//+  For "position.before-open" a STOP result blocks the opening;    |
//+  for "position.on-check-close" a STOP result closes the trade.   |
//+                                                                  |
//+ Programs and modules may define their own types too.             |
//+------------------------------------------------------------------+

// program lifecycle
#define FX_EVENT_ON_INIT                  "on-init"
#define FX_EVENT_AFTER_INIT               "after-init"
#define FX_EVENT_ON_DEINIT                "on-deinit"
#define FX_EVENT_ON_TICK                  "on-tick"
#define FX_EVENT_ON_TIMER                 "on-timer"
#define FX_EVENT_ON_NEW_CANDLE            "on-new-candle"
#define FX_EVENT_ON_CHART_EVENT           "on-chart-event"

// position lifecycle
#define FX_EVENT_POSITION_BEFORE_OPEN     "position.before-open"
#define FX_EVENT_POSITION_AFTER_OPEN      "position.after-open"
#define FX_EVENT_POSITION_ON_TRADE_TICK   "position.on-trade-tick"
#define FX_EVENT_POSITION_ON_CHECK_CLOSE  "position.on-check-close"
#define FX_EVENT_POSITION_AFTER_CLOSE     "position.after-close"
