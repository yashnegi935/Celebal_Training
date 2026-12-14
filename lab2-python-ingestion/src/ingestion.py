import json
import os
import pandas as pd


def load_config(config_path):
    with open(config_path, "r") as f:
        return json.load(f)


def read_customers(file_path):
    return pd.read_csv(file_path)


def read_events(file_path):
    return pd.read_json(file_path)


def save_dataframe(df, file_path):
    os.makedirs(os.path.dirname(file_path), exist_ok=True)
    df.to_csv(file_path, index=False)
