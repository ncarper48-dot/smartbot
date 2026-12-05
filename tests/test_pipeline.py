import pandas as pd
import numpy as np
import bot
import demo_pipeline


def make_price_series(n=50, base=100.0):
    rng = pd.date_range("2024-01-01", periods=n, freq='D')
    prices = base + np.arange(n) * 0.1 + np.sin(np.arange(n) / 4) * 5
    return pd.DataFrame(
        {"Close": prices, "High": prices + 1, "Low": prices - 1, "Volume": 1000},
        index=rng,
    )


def test_sma_signal_and_backtest():
    df = make_price_series(100)
    indicators = demo_pipeline.compute_indicators(df, sma_short=5, sma_long=20)
    sig = demo_pipeline.generate_signals(indicators)
    pnl, trades, analytics = demo_pipeline.backtest_with_risk_management(sig)
    assert indicators["sma_short"].iloc[-1] == df["Close"].iloc[-5:].mean()
    assert set(sig["signal"]) == {-1, 0, 1}
    assert isinstance(pnl, float)
    assert trades[0]["action"] == "buy"
    assert trades[-1]["action"] in {"sell", "sell_stop", "sell_final"}
    assert analytics["final_equity"] == 10000.0 + pnl


def test_run_demo_strategy(monkeypatch):
    orders = []
    def place_order(ticker, qty, **kwargs):
        order = {"ticker": ticker, "quantity": qty}
        orders.append(order)
        return {"status": "demo", "order": order}

    monkeypatch.setattr(bot, "place_market_order", place_order)
    monkeypatch.setattr(demo_pipeline, "fetch_history", lambda ticker, period='6mo', interval='1d': make_price_series(100))
    monkeypatch.setattr(demo_pipeline.time, "sleep", lambda _: None)

    report = demo_pipeline.run_demo_strategy("AAPL", short=5, long=20)
    assert "pnl" in report
    assert len(report["demo_results"]) == len(report["trades"]) == len(orders) > 0
    assert all(order["ticker"] == "AAPL" for order in orders)
