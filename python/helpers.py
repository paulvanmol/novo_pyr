"""
helpers.py - reusable functions for the Novo Nordisk PROC PYTHON workshop.
Loaded with:  filename helpers "&wsroot/python/helpers.py";  proc python infile=helpers; ...
Note: the SAS callback object is available as the global name SAS inside PROC PYTHON.
import_data / make_indicator are adapted from Lafler & Bravo (MWSUG 2024 / PharmaSUG 2026),
with two fixes: no stray 'self' argument, and the function returns the DataFrame it built.
"""
import json
import numpy as np
import pandas as pd


def import_data(file_name, export_name, delim=",", libname="work"):
    """Read a delimited file into pandas and write it to a SAS data set."""
    try:
        df = pd.read_csv(file_name, delimiter=delim, header="infer")
    except Exception as exc:
        raise RuntimeError(f"There was an issue importing {file_name}: {exc}")
    SAS.df2sd(df, f"{libname}.{export_name}")
    return df


def make_indicator(df, columns, thresholds):
    """Add <col>_indicator columns: 1 if value > threshold, 0 if not, missing if value is missing."""
    if len(columns) != len(thresholds):
        raise ValueError("columns and thresholds must have the same length")
    out = df.copy()
    for col, thr in zip(columns, thresholds):
        if col not in out.columns:
            raise ValueError(f"{col} not found in DataFrame")
        out[f"{col}_indicator"] = np.where(out[col].isna(), np.nan,
                                           (out[col] > thr).astype(float))
    return out


def load_openfda(drug, sample_path, use_api=True, limit=100):
    """Return the openFDA drug/event JSON payload; fall back to a local sample file."""
    payload = None
    if use_api:
        try:
            import requests
            url = "https://api.fda.gov/drug/event.json"
            params = {"search": f'patient.drug.medicinalproduct:"{drug}"', "limit": limit}
            resp = requests.get(url, params=params, timeout=20)
            SAS.logMessage(f"openFDA HTTP status: {resp.status_code}")
            resp.raise_for_status()
            payload = resp.json()
        except Exception as exc:
            SAS.logMessage(f"API call failed ({exc}) - using local sample file", "WARNING")
    if payload is None:
        with open(sample_path, encoding="utf-8") as f:
            payload = json.load(f)
    return payload


def reactions_frame(payload):
    """Flatten nested openFDA reports to one row per reported reaction."""
    df = pd.json_normalize(payload["results"],
                           record_path=["patient", "reaction"],
                           meta=["safetyreportid", "receivedate", "serious"],
                           errors="ignore")
    df = df.rename(columns={"reactionmeddrapt": "PT", "reactionoutcome": "OUTCOME"})
    df["receivedate"] = pd.to_datetime(df["receivedate"], format="%Y%m%d", errors="coerce")
    keep = [c for c in ["safetyreportid", "receivedate", "serious", "PT", "OUTCOME"] if c in df.columns]
    return df[keep]
