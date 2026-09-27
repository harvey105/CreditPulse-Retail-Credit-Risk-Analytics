import os
import pandas as pd
import time

# UPDATE THIS TO YOUR RAW KAGGLE CSV FOLDER
DATA_DIR = r"D:\_Python\Year4_Semester1\_Portfolio\Project 1\data_home_credit_default_risk"
OUT_DIR = os.path.join(DATA_DIR, "Full_Scale")
os.makedirs(OUT_DIR, exist_ok=True)

def process_file(filename, usecols):
    filepath = os.path.join(DATA_DIR, filename)
    if not os.path.exists(filepath):
        print(f"Skipping {filename} (not found).")
        return
    print(f"Processing {filename}...")
    df = pd.read_csv(filepath, usecols=usecols)
    df.to_csv(os.path.join(OUT_DIR, filename), index=False, na_rep='\\N')
    print(f"Saved: {len(df):,} rows.")

def main():
    start_time = time.time()
    print("Extracting 100% Full Dataset (Optimized without Bureau)...\n")

    app_cols = ['SK_ID_CURR', 'TARGET', 'AMT_INCOME_TOTAL', 'AMT_CREDIT', 'DAYS_BIRTH', 'DAYS_EMPLOYED', 'NAME_CONTRACT_TYPE', 'CODE_GENDER']
    process_file('application_train.csv', app_cols)

    prev_cols = ['SK_ID_PREV', 'SK_ID_CURR', 'NAME_CONTRACT_STATUS', 'AMT_APPLICATION', 'AMT_CREDIT']
    process_file('previous_application.csv', prev_cols)

    pos_cols = ['SK_ID_PREV', 'SK_ID_CURR', 'MONTHS_BALANCE', 'CNT_INSTALMENT', 'SK_DPD', 'SK_DPD_DEF', 'NAME_CONTRACT_STATUS']
    process_file('POS_CASH_balance.csv', pos_cols)

    cc_cols = ['SK_ID_PREV', 'SK_ID_CURR', 'MONTHS_BALANCE', 'AMT_BALANCE', 'SK_DPD', 'SK_DPD_DEF', 'NAME_CONTRACT_STATUS']
    process_file('credit_card_balance.csv', cc_cols)

    inst_cols = ['SK_ID_PREV', 'SK_ID_CURR', 'NUM_INSTALMENT_NUMBER', 'DAYS_INSTALMENT', 'DAYS_ENTRY_PAYMENT', 'AMT_INSTALMENT', 'AMT_PAYMENT']
    process_file('installments_payments.csv', inst_cols)

    print(f"\nSuccess! Total time: {time.time() - start_time:.2f} seconds.")

if __name__ == "__main__":
    main()