//+------------------------------------------------------------------+
//|                                                  EABullengle.mq5 |
//|                                  Copyright 2026, MetaQuotes Ltd. |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, MetaQuotes Ltd."
#property link      "https://www.mql5.com"
#property version   "1.00"
//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
//#property strict

#include <Trade/Trade.mqh>
CTrade trade;

input double LotSize = 0.1;
input int StopLoss   = 300;
input int TakeProfit = 600;
input int BbPeriod =20;
input double BbDeviation = 2;




int BbHandle;
double BbUpper[], BbMiddle[], BbLower[];

datetime lastCandle=0;

int OnInit()
  {
  
 
   
   BbHandle =iBands(_Symbol,_Period,BbPeriod,0,BbDeviation,PRICE_CLOSE);
   
   if(BbHandle == INVALID_HANDLE)
   {
     Print("Invalid BbHandle");
     return INIT_FAILED ;
   }
   
    ArraySetAsSeries(BbUpper,true);
    ArraySetAsSeries(BbMiddle,true);
    ArraySetAsSeries(BbLower,true);

   return(INIT_SUCCEEDED);
  }
  
  
  bool NewCandle()
  {
   datetime t = iTime(_Symbol,_Period,0);
   if(t != lastCandle)
   {
      lastCandle = t;
      return true;
   }
   return false;
  }

//+------------------------------------------------------------------+
bool HasPosition()
{
   return PositionSelect(_Symbol);
}
//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
//---
   
  }
//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
  {
//---
    if(!NewCandle()) return;

   // récupérer bandes
   if(CopyBuffer(BbHandle, UPPER_BAND, 0, 2, BbUpper) <= 0) return; // upper
   if(CopyBuffer(BbHandle, BASE_LINE, 0, 2, BbMiddle) <= 0) return; // middle
   if(CopyBuffer(BbHandle, LOWER_BAND, 0, 2, BbLower) <= 0) return; // lower

   double close1 = iClose(_Symbol, _Period, 1);
   double open1 = iOpen(_Symbol, _Period, 1);
   //double body = MathAbs(close1 - open1);


   bool buySignal  = (close1 <= BbLower[1]
                      && close1 > open1
                      //&& body > 50 * _Point
                      );
                      
   bool sellSignal = (close1 >= BbUpper[1]
                      && close1 < open1
                      //&& body > 50 * _Point
                      );

  
   if(buySignal && !HasPosition())
   {
      double price = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
      double sl = price - StopLoss * _Point;
      double tp = price + TakeProfit * _Point;

      trade.Buy(LotSize, _Symbol, price, sl, tp, "BB BUY");
   }

   if(sellSignal && !HasPosition())
   {
      double price = SymbolInfoDouble(_Symbol, SYMBOL_BID);
      double sl = price + StopLoss * _Point;
      double tp = price - TakeProfit * _Point;

      trade.Sell(LotSize, _Symbol, price, sl, tp, "BB SELL");
   }

  }
//+------------------------------------------------------------------+
