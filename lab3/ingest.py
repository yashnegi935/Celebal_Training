import json
import logging
import os
import time
from datetime import datetime, timezone
import pandas as pd
import requests

def setup_logger(log_path):
    os.makedirs(os.path.dirname(log_path), exist_ok=True)
    logger = logging.getLogger("lab3_api_ingestion")
    logger.setLevel(logging.INFO)
    if not logger.handlers:
        file_handler = logging.FileHandler(log_path, mode="w")
        formatter = logging.Formatter("%(asctime)s - %(levelname)s - %(message)s")
        file_handler.setFormatter(formatter)
        logger.addHandler(file_handler)

        stream_handler = logging.StreamHandler()
        stream_handler.setFormatter(formatter)
        logger.addHandler(stream_handler)
    return logger


def fetch_page(url, page, limit, logger, max_retries=3, timeout=10):
    params = {"_page": page, "_limit": limit}
    for attempt in range(1, max_retries + 1):
        try:
            response = requests.get(url, params=params, timeout=timeout)
            response.raise_for_status()
            data = response.json()
            return data
        except requests.exceptions.Timeout:
            logger.warning(f"Timeout on page {page}, attempt {attempt} of {max_retries}")
        except requests.exceptions.HTTPError as err:
            logger.warning(f"HTTP error on page {page}, attempt {attempt} of {max_retries}: {err}")
        except requests.exceptions.RequestException as err:
            logger.warning(f"Request failed on page {page}, attempt {attempt} of {max_retries}: {err}")
        except ValueError:
            logger.warning(f"Invalid JSON on page {page}, attempt {attempt} of {max_retries}")

        if attempt < max_retries:
            time.sleep(2)

    logger.error(f"Failed to fetch page {page} after {max_retries} attempts")
    return None


def fetch_all_users(url, logger, limit=5):
    all_records = []
    page = 1

    while True:
        logger.info(f"Fetching page {page} from {url}")
        data = fetch_page(url, page, limit, logger)

        if data is None:
            return all_records, "failed"

        if len(data) == 0:
            logger.info(f"No more records on page {page}. Pagination complete.")
            break

        all_records.extend(data)
        logger.info(f"Fetched {len(data)} records from page {page}")
        page += 1

    return all_records, "success"


def save_raw_json(records, url, status, output_path):
    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    payload = {
        "metadata": {
            "ingestion_timestamp": datetime.now(timezone.utc).isoformat(),
            "source_url": url,
            "record_count": len(records),
            "status": status
        },
        "data": records
    }
    with open(output_path, "w") as f:
        json.dump(payload, f, indent=2)


def process_and_save_csv(records, output_path):
    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    rows = []
    for user in records:
        address = user.get("address", {})
        company = user.get("company", {})
        rows.append({
            "id": user.get("id"),
            "name": user.get("name"),
            "username": user.get("username"),
            "email": user.get("email"),
            "phone": user.get("phone"),
            "website": user.get("website"),
            "city": address.get("city"),
            "company_name": company.get("name")
        })
    df = pd.DataFrame(rows)
    df.to_csv(output_path, index=False)
    return df


def main():
    base_dir = os.path.dirname(os.path.abspath(__file__))
    url = "https://jsonplaceholder.typicode.com/users"
    raw_path = os.path.join(base_dir, "raw", "users_raw.json")
    processed_path = os.path.join(base_dir, "processed", "users_processed.csv")
    log_path = os.path.join(base_dir, "logs", "ingestion.log")

    logger = setup_logger(log_path)
    logger.info("Lab 3 API-to-Raw ingestion started")

    records, status = fetch_all_users(url, logger, limit=5)

    if len(records) == 0:
        logger.warning("Empty response received. No records to process.")

    save_raw_json(records, url, status, raw_path)
    logger.info(f"Saved raw JSON to {raw_path} with status={status} and {len(records)} records")

    if len(records) > 0:
        df = process_and_save_csv(records, processed_path)
        logger.info(f"Saved processed CSV to {processed_path} with {len(df)} rows")

    logger.info("Lab 3 API-to-Raw ingestion finished")


if __name__ == "__main__":
    main()


