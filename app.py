import html
import re
from pathlib import Path

import joblib
import numpy as np
import pandas as pd
import streamlit as st

BASE = Path(__file__).parent

st.set_page_config(page_title="Mandi Price Predictor", page_icon="🌾", layout="wide")


@st.cache_resource(show_spinner="Loading model...")
def load_model():
    return joblib.load(BASE / "mandi_model.pkl")


@st.cache_data
def load_data():
    """Optional training CSV: links the dropdowns to each other."""
    path = BASE / "mundi.csv"
    return pd.read_csv(path) if path.exists() else None


model = load_model()
cols = list(model.feature_names_in_)
encoder = model.named_steps["preprocessor"].named_transformers_["cat"]
categories = {c: list(v) for c, v in zip(cols, encoder.categories_)}
data = load_data()
if data is not None and not set(cols) <= set(data.columns):
    st.warning("mundi.csv columns do not match, so filtering is off.")
    data = None

st.markdown("""
<style>
@import url('https://fonts.googleapis.com/css2?family=Manrope:wght@400;600;800&display=swap');
h1, h2, h3, p, label, button, .hero, .stat, .result {font-family: 'Manrope', sans-serif;}
.block-container {max-width: 1100px; padding-top: 5rem;}
.hero {background: linear-gradient(120deg, #064e3b, #15803d); color: #fff;
       padding: 4.5rem 2rem; text-align: center; border-radius: 20px; border-bottom: 6px solid #facc15;}
.hero h1 {color: #fff; font-size: 2.7rem; font-weight: 800; margin: 0; padding: 0;}
.hero p {color: #dcfce7; font-size: 1.1rem; margin: .5rem 0 0;}
.stats {display: flex; flex-wrap: wrap; gap: 1rem; margin: 1.2rem 0;}
.stat {flex: 1; min-width: 140px; border: 1px solid #8884; border-radius: 14px; padding: 1rem 1.3rem;}
.stat b {display: block; font-size: 1.9rem; color: #16a34a;}
.result {background: #fef9c3; color: #422006; border-left: 8px solid #eab308;
         border-radius: 16px; padding: 1.6rem 2rem; margin-top: 1rem;}
.result strong {display: block; font-size: 3rem; color: #14532d;}
.stTabs button p {font-size: 1.05rem; font-weight: 600;}
.stButton button, .stFormSubmitButton button {background: #15803d; border: 0; color: #fff;
       border-radius: 10px; padding: .7rem 1.5rem; font-weight: 600;}
.stButton button:hover, .stFormSubmitButton button:hover {background: #166534; color: #fff;}
header[data-testid="stHeader"] {display: none;}
html, [data-testid="stMain"] {scroll-behavior: smooth;}
.nav {position: fixed; top: 0; left: 0; right: 0; z-index: 999; background: #052e1c;
      display: flex; justify-content: space-between; flex-wrap: wrap; padding: .9rem 6vw;}
.nav span {color: #facc15; font-weight: 800; font-size: 1.2rem;}
.nav a {color: #fff !important; text-decoration: none; margin-left: 1.6rem; font-weight: 600;}
.nav a:hover {color: #facc15 !important;}
.cta {display: inline-block; background: #facc15; color: #052e1c !important; font-weight: 800;
      text-decoration: none !important; padding: .8rem 1.8rem; border-radius: 30px; margin-top: 1.4rem;}
.section {text-align: center; font-size: 2rem; font-weight: 800; padding: 3.5rem 0 1rem;
      scroll-margin-top: 4rem;}
.footer {background: #052e1c; color: #dcfce7; text-align: center; border-radius: 16px;
      padding: 2rem; margin-top: 3rem;}
</style>
<div class="nav"><span>🌾 MandiPrice</span><div>
<a href="#predict" target="_self">Predict</a>
<a href="#insights" target="_self">Charts</a>
<a href="#ask" target="_self">Ask</a>
<a href="#how" target="_self">How it works</a></div></div>
<div class="hero"><h1>🌾 Mandi Price Predictor</h1>
<p>Estimate crop prices across Indian markets in seconds.</p>
<a class="cta" href="#predict" target="_self">Check a price</a></div>
""", unsafe_allow_html=True)

stats = "".join(
    f"<div class='stat'><b>{len(categories[c])}</b>{name}</div>"
    for c, name in [("State", "States"), ("District", "Districts"),
                    ("Market", "Markets"), ("Commodity", "Commodities")]
)
st.markdown(f"<div class='stats'>{stats}</div>", unsafe_allow_html=True)


def predict(row):
    return float(np.ravel(model.predict(pd.DataFrame([row])[cols]))[0])


def find(question, options):
    """Longest option name that appears as whole words in the question."""
    hits = [
        o for o in options
        if re.search(rf"(?<!\w){re.escape(str(o).strip().lower())}(?!\w)", question.lower())
    ]
    return max(hits, key=lambda o: len(str(o)), default=None)


def section(anchor, title):
    st.markdown(f"<div class='section' id='{anchor}'>{title}</div>", unsafe_allow_html=True)

values = {}
section("predict", "Predict a price")
with st.container():
    filtered = data
    left, right = st.columns(2, gap="large")
    left = left.container(border=True)
    right = right.container(border=True)
    left.subheader("Location")
    right.subheader("Crop details")
    for i, col in enumerate(cols):
        options = categories[col]
        if filtered is not None:
            seen = set(filtered[col].dropna())
            options = [o for o in options if o in seen] or options
        box = left if i < 3 else right
        values[col] = box.selectbox(col, options)
        if filtered is not None:
            filtered = filtered[filtered[col] == values[col]]

    if st.button("Predict price", type="primary", use_container_width=True):
        price = predict(values)
        where = html.escape(f"{values['Commodity']} at {values['Market']}, {values['District']}, {values['State']}")
        st.markdown(
            f"<div class='result'>Estimated price<strong>₹ {price:,.0f}</strong>{where}</div>",
            unsafe_allow_html=True,
        )

section("insights", "Market insights")
PRICE = "Modal_x0020_Price"
if data is None or PRICE not in data.columns:
    st.info("Put mundi.csv in the app folder to see the charts.")
else:
    st.caption("Prices are modal prices from mundi.csv, in ₹ per quintal.")
    crops = sorted(data["Commodity"].unique())
    crop = st.selectbox(
        "Crop for price comparison", crops,
        index=crops.index(values["Commodity"]) if values["Commodity"] in crops else 0,
    )
    rows = data[data["Commodity"] == crop]
    for column, name, amount in zip(
        st.columns(3), ["Lowest", "Median", "Highest"],
        [rows[PRICE].min(), rows[PRICE].median(), rows[PRICE].max()],
    ):
        column.metric(f"{name} price", f"₹ {amount:,.0f}")

    def chart(column, title, series, label):
        with column.container(border=True):
            st.subheader(title)
            table = series.rename(label).rename_axis("Name").reset_index()
            st.bar_chart(table, x="Name", y=label, color="#16a34a", horizontal=True, sort=f"-{label}")

    left, right = st.columns(2)
    chart(left, f"{crop}: price by state",
          rows.groupby("State")[PRICE].median(), "Median price")
    chart(right, f"{crop}: top 10 markets",
          rows.groupby("Market")[PRICE].median().nlargest(10), "Median price")
    left, right = st.columns(2)
    chart(left, "Most reported crops",
          data["Commodity"].value_counts().head(10), "Records")
    chart(right, "Records by state",
          data["State"].value_counts().head(10), "Records")

section("ask", "Ask a question")
with st.container():
    st.write("Example: What is the price of Onion in Pune?")
    st.caption("Details you do not mention are taken from the prediction form.")
    if "chat" not in st.session_state:
        st.session_state.chat = []

    with st.form("ask", clear_on_submit=True):
        question = st.text_input("Your question")
        sent = st.form_submit_button("Get answer")

    if sent and question.strip():
        found = {c: find(question, categories[c]) for c in cols}
        found = {c: v for c, v in found.items() if v is not None}
        if not found:
            answer = "I could not find a crop or place name. Please use the spelling shown in the dropdowns."
        else:
            row = {**values, **found}
            if data is not None:
                match = data
                for c, v in found.items():
                    match = match[match[c] == v]
                if match.empty:
                    row = None
                else:
                    # Keep the tab's choices where they fit, else use the most common value
                    for c in cols:
                        same = match[match[c] == values[c]]
                        if same.empty:
                            same = match[match[c] == match[c].mode().iloc[0]]
                        match = same
                        row[c] = match[c].iloc[0]
            if row is None:
                answer = "There is no record for that combination in the data."
            else:
                used = ", ".join(f"{c}: {row[c]}" for c in cols)
                answer = f"Estimated price: **₹ {predict(row):,.0f}**\n\nBased on {used}"
                if data is None:
                    answer += "\n\nPlease check these details. Without mundi.csv the app cannot verify that they belong together."
        st.session_state.chat.insert(0, (question, answer))

    for q, a in st.session_state.chat:
        with st.chat_message("user"):
            st.write(q)
        with st.chat_message("assistant"):
            st.markdown(a)

section("how", "How it works")
steps = [
    ("1. Choose", "Select your location and crop details."),
    ("2. Predict", "The Random Forest model estimates the price."),
    ("3. Compare", "Check the estimate against your local mandi before selling."),
]
for column, (title, text) in zip(st.columns(3), steps):
    with column.container(border=True):
        st.subheader(title)
        st.write(text)

st.markdown(
    "<div class='footer'>Predictions are model estimates. Actual market prices may differ.</div>",
    unsafe_allow_html=True,
)