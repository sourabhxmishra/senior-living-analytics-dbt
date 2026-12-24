"""Streamlit dashboard over the dbt marts in senior_living.duckdb.

Run `dbt build --profiles-dir .` first, then:
    pip install -r requirements-dashboard.txt
    streamlit run app/streamlit_app.py
"""

import duckdb
import plotly.express as px
import streamlit as st

st.set_page_config(page_title="Sunrise Valley Senior Living", layout="wide")
st.title("Sunrise Valley Senior Living — analytics")
st.caption("Fictional operator, fully synthetic data.")

con = duckdb.connect("senior_living.duckdb", read_only=True)

occupancy = con.execute(
    "select date_day, community_name, occupancy_pct from fct_occupancy_daily order by 1, 2"
).df()
moves = con.execute(
    """
    select date_trunc('month', event_date)::date as month, event_type, count(*) as events
    from fct_move_events group by all order by 1, 2
    """
).df()
turnover = con.execute(
    "select month_start_date, community_name, turnover_rate_pct from fct_staff_turnover order by 1, 2"
).df()

st.subheader("Occupancy % by community")
st.plotly_chart(
    px.line(occupancy, x="date_day", y="occupancy_pct", color="community_name"),
    use_container_width=True,
)

st.subheader("Move-ins vs move-outs by month")
st.plotly_chart(
    px.bar(moves, x="month", y="events", color="event_type", barmode="group"),
    use_container_width=True,
)

st.subheader("Monthly staff turnover rate % by community")
st.plotly_chart(
    px.line(turnover, x="month_start_date", y="turnover_rate_pct", color="community_name"),
    use_container_width=True,
)
