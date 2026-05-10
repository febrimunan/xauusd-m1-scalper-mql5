//+------------------------------------------------------------------+
//|                                         XAUUSD_M1_Scalper.mq5    |
//|                                  Copyright 2026, Wingman Assistant|
//|                                             https://emergent.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Wingman Assistant"
#property link      "https://emergent.com"
#property version   "1.00"
#property strict
#property tester_everytick_calculate

//--- input parameters
input double   RiskPercent = 1.0;       // Risk per trade in %
input int      OpeningRangeMin = 5;     // Opening range in minutes
input double   TP_Multiplier = 1.5;     // Take Profit as multiple of range
input long     MagicNumber = 123456;    // Magic number for orders

//--- global variables
double highRange = 0;
double lowRange = 0;
bool   rangeDefined = false;
bool   tradeExecuted = false;

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
{
   Print("XAUUSD M1 Scalper Started. Monitoring Monday Open...");
   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
{
   // Check if it's Monday
   MqlDateTime dt;
   TimeCurrent(dt);
   if(dt.day_of_week != 1) return; // Only trade on Mondays

   // Define the opening range (Server time for 00:00 - 00:05)
   // Adjust based on your broker's server time offset
   if(!rangeDefined && dt.hour == 0 && dt.min >= OpeningRangeMin)
   {
      int barIndex = iBarShift(_Symbol, PERIOD_M1, StringToTime(IntegerToString(dt.year)+"."+IntegerToString(dt.mon)+"."+IntegerToString(dt.day)+" 00:00"));
      highRange = iHigh(_Symbol, PERIOD_M1, iHighest(_Symbol, PERIOD_M1, MODE_HIGH, OpeningRangeMin, barIndex));
      lowRange = iLow(_Symbol, PERIOD_M1, iLowest(_Symbol, PERIOD_M1, MODE_LOW, OpeningRangeMin, barIndex));
      rangeDefined = true;
      Print("Opening Range Defined: High=", highRange, " Low=", lowRange);
   }

   if(rangeDefined && !tradeExecuted)
   {
      double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
      double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
      
      // Breakout High -> Buy
      if(ask > highRange)
      {
         double sl = lowRange;
         double tp = ask + (highRange - lowRange) * TP_Multiplier;
         if(ExecuteTrade(ORDER_TYPE_BUY, ask, sl, tp))
         {
            tradeExecuted = true;
            Print("Buy Trade Executed at ", ask);
         }
      }
      // Breakout Low -> Sell
      else if(bid < lowRange)
      {
         double sl = highRange;
         double tp = bid - (highRange - lowRange) * TP_Multiplier;
         if(ExecuteTrade(ORDER_TYPE_SELL, bid, sl, tp))
         {
            tradeExecuted = true;
            Print("Sell Trade Executed at ", bid);
         }
      }
   }
}

//+------------------------------------------------------------------+
//| Execute Trade with Risk Management                               |
//+------------------------------------------------------------------+
bool ExecuteTrade(ENUM_ORDER_TYPE type, double price, double sl, double tp)
{
   double stopDistance = MathAbs(price - sl);
   if(stopDistance <= 0) return false;

   double balance = AccountInfoDouble(ACCOUNT_BALANCE);
   double riskAmount = balance * (RiskPercent / 100.0);
   double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   double tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   
   double lotSize = riskAmount / (stopDistance / tickSize * tickValue);
   lotSize = NormalizeLot(lotSize);

   MqlTradeRequest request = {0};
   MqlTradeResult  result  = {0};

   request.action   = TRADE_ACTION_DEAL;
   request.symbol   = _Symbol;
   request.volume   = lotSize;
   request.type     = type;
   request.price    = price;
   request.sl       = sl;
   request.tp       = tp;
   request.deviation = 10;
   request.magic    = MagicNumber;
   request.comment  = "M1 Monday Scalp";
   request.type_filling = ORDER_FILLING_IOC;

   if(!OrderSend(request, result))
   {
      Print("OrderSend failed with error: ", GetLastError());
      return false;
   }
   return true;
}

//--- Lot Normalization
double NormalizeLot(double lot)
{
   double minLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double maxLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   double step   = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   double res = MathFloor(lot / step) * step;
   if(res < minLot) res = minLot;
   if(res > maxLot) res = maxLot;
   return res;
}
