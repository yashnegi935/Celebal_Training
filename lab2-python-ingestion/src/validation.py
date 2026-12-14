import pandas as pd


def check_required_columns(df, required_columns):
    missing = []
    for col in required_columns:
        if col not in df.columns:
            missing.append(col)
    return missing


def check_null_thresholds(df, threshold=0.2):
    flagged = {}
    total_rows = len(df)
    if total_rows == 0:
        return flagged
    for col in df.columns:
        null_ratio = df[col].isna().sum() / total_rows
        if null_ratio > threshold:
            flagged[col] = round(float(null_ratio), 3)
    return flagged


def validate_customers(df):
    valid_segments = ["Consumer", "Corporate", "Home Office"]
    parsed_dates = pd.to_datetime(df["signup_date"], errors="coerce")
    is_duplicate = df.duplicated(subset=["customer_id"], keep="first")

    valid_rows = []
    rejected_rows = []

    for idx, row in df.iterrows():
        reasons = []
        if pd.isna(row["customer_id"]) or str(row["customer_id"]).strip() == "":
            reasons.append("missing customer_id")
        if pd.isna(row["name"]) or str(row["name"]).strip() == "":
            reasons.append("missing name")
        if pd.isna(row["city"]) or str(row["city"]).strip() == "":
            reasons.append("missing city")
        if pd.isna(row["state"]) or str(row["state"]).strip() == "":
            reasons.append("missing state")
        if pd.isna(row["segment"]) or str(row["segment"]).strip() == "":
            reasons.append("missing segment")
        elif str(row["segment"]).strip() not in valid_segments:
            reasons.append("invalid segment value")
        if pd.isna(parsed_dates.loc[idx]):
            reasons.append("invalid signup_date")
        if is_duplicate.loc[idx]:
            reasons.append("duplicate customer_id")

        if reasons:
            bad_row = row.to_dict()
            bad_row["rejection_reason"] = "; ".join(reasons)
            rejected_rows.append(bad_row)
        else:
            valid_rows.append(row.to_dict())

    valid_df = pd.DataFrame(valid_rows, columns=df.columns)
    rejected_df = pd.DataFrame(rejected_rows, columns=list(df.columns) + ["rejection_reason"])
    return valid_df, rejected_df


def validate_events(df):
    parsed_times = pd.to_datetime(df["event_time"], errors="coerce")
    is_duplicate = df.duplicated(subset=["event_id"], keep="first")

    valid_rows = []
    rejected_rows = []

    for idx, row in df.iterrows():
        reasons = []
        if pd.isna(row["event_id"]) or str(row["event_id"]).strip() == "":
            reasons.append("missing event_id")
        if pd.isna(row["order_id"]) or str(row["order_id"]).strip() == "":
            reasons.append("missing order_id")
        else:
            try:
                order_num = int(float(row["order_id"]))
                if order_num <= 0:
                    reasons.append("invalid order_id (must be positive)")
            except (ValueError, TypeError):
                reasons.append("invalid order_id data type")
        if pd.isna(row["event_type"]) or str(row["event_type"]).strip() == "":
            reasons.append("missing event_type")
        if pd.isna(row["source"]) or str(row["source"]).strip() == "":
            reasons.append("missing source")
        if pd.isna(parsed_times.loc[idx]):
            reasons.append("invalid event_time")
        if is_duplicate.loc[idx]:
            reasons.append("duplicate event_id")

        if reasons:
            bad_row = row.to_dict()
            bad_row["rejection_reason"] = "; ".join(reasons)
            rejected_rows.append(bad_row)
        else:
            valid_rows.append(row.to_dict())

    valid_df = pd.DataFrame(valid_rows, columns=df.columns)
    rejected_df = pd.DataFrame(rejected_rows, columns=list(df.columns) + ["rejection_reason"])
    return valid_df, rejected_df
