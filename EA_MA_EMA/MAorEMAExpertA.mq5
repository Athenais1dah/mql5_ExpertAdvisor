//+------------------------------------------------------------------+
//|                                               MAorEMAExpertA.mq5 |
//|                                  Copyright 2026, MetaQuotes Ltd. |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, MetaQuotes Ltd."
#property link      "https://www.mql5.com"
#property version   "1.00"

#include <Trade\Trade.mqh> // Bibliothèque intégrée pour gérer les trades facilement
CTrade trade;

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+

input int InpMAPeri = 14;         
// Choisir le type de moyenne mobile         
input ENUM_MA_METHOD InpMAMethod = MODE_SMA;

input double InpLot = 0.1;
input int slDistance = 600;
input int tpDistance = 1200;

double maBuffer[];
double closeBuffer[];
string signal = "";
int maHandle;


int OnInit()
  {
//---
      maHandle = iMA(_Symbol, _Period, InpMAPeri, 0, InpMAMethod, PRICE_CLOSE);
     
      if(maHandle == INVALID_HANDLE)
      {
        Print("Erreur de chargement de l'indicateur MA.");
        return(INIT_FAILED);
      }

   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
//---
    IndicatorRelease(maHandle);
    Comment("");
  }
//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
  {
//---
       double Ask = NormalizeDouble(SymbolInfoDouble(_Symbol, SYMBOL_ASK),_Digits);
       double Bid = NormalizeDouble(SymbolInfoDouble(_Symbol, SYMBOL_BID),_Digits);
      
       ArraySetAsSeries(maBuffer, true);
       ArraySetAsSeries(closeBuffer, true);
       
       if(CopyBuffer(maHandle, 0, 0, 3, maBuffer) <= 0) return;
       
       
       if(CopyClose(_Symbol, _Period, 0, 3, closeBuffer) <= 0) return;
       
       signal = "";
       
       if(closeBuffer[1] > maBuffer[1] && closeBuffer[2] <= maBuffer[2])
          signal = "buy";
       
       else if(closeBuffer[1] < maBuffer[1] && closeBuffer[2] >= maBuffer[2])
          signal = "sell";
       
       
       if(signal == "buy" && PositionsTotal() < 1)
       {
         double sl = Ask - (slDistance * _Point);
         double tp = Ask + (tpDistance * _Point);
         trade.Buy(InpLot, _Symbol, Ask, sl, tp, "Buy MA"); 
       }      
       
       else if(signal == "sell" && PositionsTotal() < 1)
       {
         double sl = Bid + (slDistance * _Point);
         double tp = Bid - (tpDistance * _Point);
         trade.Sell(InpLot, _Symbol, Bid, sl, tp, "Sell MA"); 
       }
       
       Comment("--- MOVING AVERAGE EA ---",
               "\nMA Period : ", InpMAPeri,
               "\nMA Value : ", NormalizeDouble(maBuffer[1], _Digits),
               "\nThe signal is now : ", signal);
  }
//+------------------------------------------------------------------+
