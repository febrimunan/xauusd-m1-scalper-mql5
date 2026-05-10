# XAUUSD M1 Scalper EA

This Expert Advisor is designed for MetaTrader 5 to trade gold (XAUUSD) on the M1 timeframe during high-volatility sessions, specifically the Monday market opening.

## Strategy Overview
- **Timeframe:** M1
- **Asset:** XAUUSD
- **Logic:** Monday Opening Range Breakout (ORB). It monitors the first 5 minutes of the Monday session (WIB 05:00 - 05:05) and executes trades on a confirmed breakout of that range.
- **Risk Management:** 1% risk per trade, Stop Loss at the opposite side of the range, Take Profit at 1.5x ATR.

## Installation
1. Open MetaTrader 5.
2. Go to `File -> Open Data Folder`.
3. Navigate to `MQL5/Experts`.
4. Copy `XAUUSD_M1_Scalper.mq5` into that folder.
5. Restart MetaTrader 5 or refresh the Navigator panel.
6. Compile the code (F7 in MetaEditor).
7. Drag the EA onto an M1 XAUUSD chart.

## Disclaimer
Trading gold carries high risk. This EA is for educational purposes. Always test on a demo account first.