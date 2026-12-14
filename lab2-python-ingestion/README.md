# Lab 2: Python Ingestion and Validation

## Project Objective
The objective of this lab is to build a simple, reliable data ingestion and validation pipeline using Python, Pandas, and Jupyter Notebook. It reads raw retail datasets, checks schema and data quality rules, separates clean records from invalid ones with clear rejection reasons, and logs the pipeline execution.

---

## Dataset Description
Two synthetic retail datasets are stored in `data/input/`:
1. **`customers.csv`** (30 records):
   - Columns: `customer_id`, `name`, `city`, `state`, `signup_date`, `segment`
   - Intentional issues: duplicate `customer_id`s (`C005`, `C012`), missing values (`city`, `name`, `segment`), invalid dates (`2025-02-30`, `not_a_date`), and an invalid `segment` value (`12345`).
2. **`events.json`** (40 records):
   - Columns: `event_id`, `order_id`, `event_time`, `event_type`, `source`
   - Intentional issues: duplicate `event_id`s (`E004`, `E018`), missing values (`order_id`, `source`, `event_type`), invalid timestamps (`2025-13-45 10:00:00`, `invalid_time`), and invalid `order_id` values (`"abc"`, `-105`).

---

## Folder Structure
```text
lab2-python-ingestion/
├── config/
│   └── config.json
├── data/
│   ├── input/
│   │   ├── customers.csv
│   │   └── events.json
│   └── output/
│       ├── customers_clean.csv
│       └── events_clean.csv
├── logs/
│   └── ingestion.log
├── notebooks/
│   └── lab2_ingestion.ipynb
├── rejected/
│   ├── customers_rejected.csv
│   └── events_rejected.csv
├── src/
│   ├── ingestion.py
│   ├── logger.py
│   └── validation.py
├── requirements.txt
└── README.md
```

---

## Libraries Used
- `pandas`: DataFrame loading, inspection, date parsing, duplicate detection, and CSV export.
- `jupyter`: Interactive notebook environment.
- `json`, `os`, `logging`: Python standard library modules for config loading, path handling, and logging.

---

## How to Install Dependencies
Create a virtual environment (optional) and install the required packages:
```bash
cd lab2-python-ingestion
pip3 install -r requirements.txt
```

---

## How to Run the Notebook
1. Start Jupyter Notebook from the `lab2-python-ingestion/` directory:
   ```bash
   jupyter notebook
   ```
2. Open `notebooks/lab2_ingestion.ipynb`.
3. Run all cells from top to bottom (`Kernel -> Restart & Run All`).

---

## Expected Output Files
After running the notebook, the following files are generated:
- **`data/output/customers_clean.csv`**: Validated customer records.
- **`data/output/events_clean.csv`**: Validated event records.
- **`rejected/customers_rejected.csv`**: Rejected customer records with a `rejection_reason` column.
- **`rejected/events_rejected.csv`**: Rejected event records with a `rejection_reason` column.
- **`logs/ingestion.log`**: Execution log recording start time, row counts, and completion status.
