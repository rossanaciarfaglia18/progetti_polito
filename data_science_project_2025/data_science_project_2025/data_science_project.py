# ============================================
# SETUP & IMPORT
# ============================================
"""python -m pip install xgboost"""
import numpy as np
import pandas as pd
import os
import matplotlib.pyplot as plt
from sklearn.model_selection import train_test_split, RandomizedSearchCV
from sklearn.metrics import mean_absolute_error, r2_score, mean_squared_error
from sklearn.pipeline import Pipeline
from sklearn.impute import SimpleImputer
from xgboost import XGBRegressor
from scipy.stats import randint, uniform, loguniform


# ============================================
# FUNCTION DEFINITIONS 
# ============================================
# Function to define the outliers for each set 
def outlier_report_iqr_by_split(X_df: pd.DataFrame,
                                train_mask: np.ndarray,
                                valid_mask: np.ndarray,
                                test_mask:  np.ndarray,
                                iqr_k: float = 1.5):
    
    # IQR thresholds estimated on the TRAIN set, then outlier counts/percentages for each split..
    X = X_df.select_dtypes(include=[np.number]).copy() # I select only numeric columns
    X_train = X.loc[train_mask] # I consider only the training set to define the outliers

    q1 = X_train.quantile(0.25) 
    q3 = X_train.quantile(0.75)
    iqr = q3 - q1
    lower = q1 - iqr_k * iqr
    upper = q3 + iqr_k * iqr
    
    # This function is used to define the statistics on outliers for a specific cols
    def statistics_for_outliers(col, mask, lo, up):
        s = pd.to_numeric(X.loc[mask, col], errors="coerce")
        out = s.lt(lo) | s.gt(up) # It defines values below a lower bound and above an upper bound
        n = s.notna().sum()
        n_out = int(out.sum())
        pct = (n_out / n * 100.0) if n > 0 else np.nan
        out_vals = s[out]
        return n, n_out, (round(pct, 2) if n > 0 else np.nan), (out_vals.min() if n_out > 0 else np.nan), (out_vals.max() if n_out > 0 else np.nan)

    rows = []
    for col in X.columns:
        #bounds of the current cols
        lo = lower.get(col, np.nan)
        up = upper.get(col, np.nan)

        # for every split, I can define the values to define outliers
        n_train, nout_train, pct_train, omin_tr, omax_tr = statistics_for_outliers(col, train_mask, lo, up)
        n_valid, nout_valid, pct_valid, omin_va, omax_va = statistics_for_outliers(col, valid_mask, lo, up)
        n_test,  nout_test,  pct_test, omin_te, omax_te = statistics_for_outliers(col, test_mask,  lo, up)

        rows.append({
            "feature": col,
            "lower": lo, "upper": up,
            "n_train": n_train, "n_out_train": nout_train, "pct_out_train": pct_train, "out_min_train": omin_tr, "out_max_train": omax_tr,
            "n_valid": n_valid, "n_out_valid": nout_valid, "pct_out_valid": pct_valid, "out_min_valid": omin_va, "out_max_valid": omax_va,
            "n_test":  n_test,  "n_out_test":  nout_test,  "pct_out_test":  pct_test, "out_min_test":  omin_te, "out_max_test":  omax_te,
        })

    rep = pd.DataFrame(rows).sort_values("pct_out_train", ascending=False, kind="mergesort").reset_index(drop=True)
    return rep


# Return a DataFrame with importances (weight-based) in descending order.
def xgb_importances_dataframe(pipe, feature_names):
    booster = pipe.named_steps["xgb"]
    importances = booster.feature_importances_
    if len(feature_names) != len(importances):
        # fallback a f0,f1,... se i nomi non combaciano
        feature_names = [f"f{i}" for i in range(len(importances))]
    importance_df = (pd.DataFrame({"feature": feature_names, "importance": importances})
                .sort_values("importance", ascending=False)
                .reset_index(drop=True))
    return importance_df



# ============================================
# PATHS
# ============================================
dev_path  = r"C:\Users\Rossana Ciarfaglia\Desktop\fall_project_2025\development.csv"
eval_path = r"C:\Users\Rossana Ciarfaglia\Desktop\fall_project_2025\evaluation.csv"
df_dev_train_valid = pd.read_csv(dev_path)
df_eval            = pd.read_csv(eval_path)

# ============================================
# RANDOM SPLIT (80% train, 20% valid)
# ============================================
df_dev, df_valid = train_test_split(
    df_dev_train_valid, test_size=0.2, random_state=345926
)
df_dev["split"]   = "train"
df_valid["split"] = "valid"
df_eval["split"]  = "test"

# I create a unique DataFrame to perform the following operations
df = pd.concat([df_dev, df_valid, df_eval], sort=False, ignore_index=True)
# ============================================
# RANDOM SPLIT (80% train, 20% valid)
# ============================================
df_dev, df_valid = train_test_split(
    df_dev_train_valid, test_size=0.2, random_state=345926
)
df_dev["split"]   = "train"
df_valid["split"] = "valid"
df_eval["split"]  = "test"

# I create a unique DataFrame to perform the following operations
df = pd.concat([df_dev, df_valid, df_eval], sort=False, ignore_index=True)

# ============================================
# DATA ANALYSIS
# ============================================
# In the dataset there are Nan in num_keywords, num_imgs and num_videos
# analysing the features, "n_tokens_content" has a lot of 0 --> it is not possibile, it could be substitute it to 0
denominator = pd.to_numeric(df["n_tokens_content"], errors="coerce").replace(0, np.nan)
# ============================================
# FEATURE ENGINEERING
# ============================================
# density of links in the document
df["hrefs_per_token"]         = df["num_hrefs"] / denominator
# density of keywords in document
df["keywords_per_token"]      = df["num_keywords"] / denominator
# density of media in document
# df["media_per_token"]         = (df["num_imgs"] + df["num_videos"]) / denominator
df["imgs_per_token"]         = (df["num_imgs"]) / denominator
df["video_per_token"]         = (df["num_videos"]) / denominator

# to delete correlations between features, I remove these features
df.drop(columns=[c for c in ["n_tokens_content"] if c in df.columns], inplace=True)


# LDA
LDA_cols = [c for c in df.columns if c.startswith("LDA_")]
# I create a new variable to define the average amount of information contained in a single observation of that variable.
p = df[LDA_cols].clip(lower=1e-12)
df["lda_entropy"] = -(p * np.log(p)).sum(axis=1)

# DATA CHANNEL AND WEEKDAY
# mean of shares for each channel and weekday
# I compute the mean of shares for each channel and weekday
avg_shares_per_channel = df_dev.groupby("data_channel")["shares"].mean().to_dict() if "data_channel" in df_dev.columns else {}
avg_shares_per_weekday = df_dev.groupby("weekday")["shares"].mean().to_dict()     if "weekday"      in df_dev.columns else {}
# I compute the relative frequency for each weekday in the train set
weekday_relative_freq = df_dev["weekday"].value_counts(normalize=True).to_dict() if "weekday" in df_dev.columns else {}
df["avg_shares_by_channel"] = df["data_channel"].map(avg_shares_per_channel)
df["avg_shares_by_weekday"] = df["weekday"].map(avg_shares_per_weekday)
df["weekday_rate"]          = df["weekday"].map(weekday_relative_freq)

# One-Hot Encoding
# "data_channel" and "weekday" are categoricals
df = pd.get_dummies(df, columns=["data_channel"], prefix="channel", dummy_na=False)
df = pd.get_dummies(df, columns=["weekday"], prefix="weekday", dummy_na=False)

# ============================================
# Drops
# ============================================
df = df.drop(columns=[c for c in ("id", "url") if c in df.columns])

# KW_*
# Some of the kw_* features have a lot of unstable values.
kw_cols = [c for c in df.columns if c.startswith("kw_")]
# I maintain the most informative ones.
keep_kw = {"kw_min_avg", "kw_avg_avg", "kw_max_avg"}

# and I drop the others
drop_kw = [c for c in kw_cols if c not in keep_kw]
df = df.drop(columns=drop_kw, errors="ignore")

# but the most informative kw_* features have a lot of outliers --> I apply the log1p to manage this problem
df["kw_min_avg"] = pd.to_numeric(df["kw_min_avg"], errors="coerce")
df["kw_min_avg"] = df["kw_min_avg"].mask(df["kw_min_avg"] < 0, 0)

for col in list(keep_kw):
    if col in df.columns:
        df[f"log1p_{col}"] = np.log1p(df[col])
        df.drop(columns=[col], inplace=True, errors="ignore") # I drop the original features


df[f"log1p_num_hrefs"] = np.log1p(pd.to_numeric(df["num_hrefs"], errors="coerce").clip(lower=0))
df.drop(columns=["num_hrefs"], inplace=True, errors="ignore")



# ====================================
# Train / Valid / Test split
# ============================================
target = "shares"
assert "split" in df.columns, "Manca la colonna 'split'!"

feature_names = [c for c in df.columns if c not in (target, "split")]
X_df = df[feature_names].apply(pd.to_numeric, errors="coerce")
y = pd.to_numeric(df[target], errors="coerce").values if target in df.columns else None

train_mask = df["split"].eq("train").values
valid_mask = df["split"].eq("valid").values
test_mask  = df["split"].eq("test").values

# Partitions
X_train, y_train = X_df[train_mask].values, y[train_mask]
X_valid, y_valid = X_df[valid_mask].values, y[valid_mask]
X_test           = X_df[test_mask].values
y_test           = y[test_mask] if y is not None else None


"""
# Report for each split
report_splits = outlier_report_iqr_by_split(X_df, train_mask, valid_mask, test_mask, iqr_k=1.5)
print("\n>>> OUTLIER REPORT by split (prime 55):")
print(report_splits.head(55))
"""

# ============================================
# XGB PIPELINE + RANDOMIZED SEARCH
# ============================================
base_xgb = XGBRegressor(
    objective="count:poisson",
    tree_method="hist",
    random_state=345926,
    n_jobs=-1,
    eval_metric="rmse"
)

pipe = Pipeline([
    ("imp", SimpleImputer(strategy="median")),
    ("xgb", base_xgb)
])

# Optimization for parameters
param_distributions = {
    "xgb__n_estimators": randint(600, 4000),
    "xgb__learning_rate": loguniform(0.01, 0.2),  # ~[0.01, 0.2]
    "xgb__max_depth": randint(4, 11),
    "xgb__subsample": uniform(0.6, 0.4),          # ~[0.6, 1.0]
    "xgb__colsample_bytree": uniform(0.6, 0.4),   # ~[0.6, 1.0]
    "xgb__min_child_weight": loguniform(0.5, 20), # robustezza
    "xgb__reg_lambda": loguniform(0.5, 50),       # L2
    "xgb__reg_alpha": loguniform(1e-3, 10),       # L1
}

# I try the method with weight on outliers, but it performs better without them
sample_weight_train = None 

search = RandomizedSearchCV(
    estimator=pipe,
    param_distributions=param_distributions,
    n_iter=40,
    cv=3,
    scoring="neg_root_mean_squared_error",  
    verbose=1,
    random_state=345926,
    n_jobs=-1,
    refit=True     
)


Xtr_df = pd.DataFrame(X_train, columns=feature_names)

search.fit(Xtr_df, y_train, **({"xgb__sample_weight": sample_weight_train} if sample_weight_train is not None else {}))

"""
print("\n=== BEST PARAMS ===")
print(search.best_params_)
print(f"CV best RMSE: {(-search.best_score_):.2f}")
"""

# Validation on VALID SET
Xva_df = pd.DataFrame(X_valid, columns=feature_names)
best_pipe = search.best_estimator_
pred_va = best_pipe.predict(Xva_df)

rmse = np.sqrt(mean_squared_error(y_valid, pred_va))
mae  = mean_absolute_error(y_valid, pred_va)
r2   = r2_score(y_valid, pred_va)
print(f"VALID | R2={r2:.4f}  RMSE={rmse:.2f}  MAE={mae:.2f}")

# FEATURE IMPORTANCE
importance_best = xgb_importances_dataframe(best_pipe, feature_names)
importance_df = xgb_importances_dataframe(best_pipe, feature_names)


# ============================================
# TEST + SUBMISSION 
# ============================================
y_pred_test = best_pipe.predict(pd.DataFrame(X_test, columns=feature_names))

eval_ids = pd.read_csv(eval_path)["id"].astype(int).values
submission = pd.DataFrame({"Id": eval_ids, "Predicted": y_pred_test})

out_dir = os.path.dirname(eval_path)  
out_path = os.path.join(out_dir, "submission.csv")

submission.to_csv(out_path, index=False, lineterminator="\n")
print(f"✅ Salvato: {out_path}")
