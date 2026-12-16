# Lab 3: API-to-Raw Ingestion

## Project Objective
This project fetches user data from the JSONPlaceholder REST API (`https://jsonplaceholder.typicode.com/users`), stores the raw API response with ingestion metadata in JSON format, extracts selected fields into a processed CSV using Pandas, and logs the entire execution.

---

## Folder Structure
```text
lab3/
├── logs/
│   └── ingestion.log
├── processed/
│   └── users_processed.csv
├── raw/
│   └── users_raw.json
├── ingest.py
├── requirements.txt
└── README.md
```

---

## How to Install and Run
1. Navigate to the `lab3` folder:
   ```bash
   cd lab3
   ```
2. Install dependencies:
   ```bash
   pip3 install -r requirements.txt
   ```
3. Run the ingestion script:
   ```bash
   python3 ingest.py
   ```

---

## Error Handling and Retry Logic
- **Timeouts**: Each API request uses a 10-second timeout (`timeout=10`).
- **HTTP & Request Errors**: Uses `response.raise_for_status()` and catches `Timeout`, `HTTPError`, `RequestException`, and invalid JSON errors.
- **Retries**: Failed requests are retried up to **3 times** (`max_retries=3`) with a 2-second pause between attempts.
- **Empty Responses**: Pagination stops cleanly when the API returns an empty list (`[]`), and empty datasets are logged as warnings.

---

## Output Files
- **`raw/users_raw.json`**: Original API response wrapped with metadata (`ingestion_timestamp`, `source_url`, `record_count`, `status`).
- **`processed/users_processed.csv`**: Clean CSV containing `id`, `name`, `username`, `email`, `phone`, `website`, `city`, and `company_name`.
- **`logs/ingestion.log`**: Timestamped log of API calls, retries, and saved file counts.
