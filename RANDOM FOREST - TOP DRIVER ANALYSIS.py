{
 "cells": [],
 "metadata": {},
 "nbformat": 4,
 "nbformat_minor": 5
}
# RANDOM FOREST - TOP DRIVER ANALYSIS
# WITH RANDOMIZED SEARCH CV

# ---------------------------------
# 1. IMPORT LIBRARIES
# ---------------------------------

import pandas as pd
import numpy as np

from sklearn.model_selection import (
    train_test_split,
    RandomizedSearchCV
)

from sklearn.ensemble import (
    RandomForestRegressor
)

from sklearn.metrics import (
    r2_score,
    mean_absolute_error,
    mean_squared_error
)


# ---------------------------------
# 2. SELECT FEATURES
# ---------------------------------

X = data[[
    'Electricity',
    'Diesel',
    'Production',
    'Downtime',
    'Moisture',
    'Transport_Distance',
    'Raw_Material'
]]


# ---------------------------------
# 3. SELECT TARGET
# ---------------------------------

y = data['Carbon_Intensity']


# ---------------------------------
# 4. TRAIN TEST SPLIT
# ---------------------------------

X_train, X_test, \
y_train, y_test = train_test_split(
    X,
    y,
    test_size=0.20,
    random_state=42
)


# ---------------------------------
# 5. CREATE BASE MODEL
# ---------------------------------

model = RandomForestRegressor(
    random_state=42
)







# ---------------------------------
# 6. HYPERPARAMETERS
# ---------------------------------

parameters = {

    'n_estimators':
        [100, 200, 300, 500],

    'max_depth':
        [5, 10, 20, None],

    'min_samples_split':
        [2, 5, 10],

    'min_samples_leaf':
        [1, 2, 4],

    'max_features':
        ['sqrt', 'log2', 1.0]
}


# ---------------------------------
# 7. RANDOMIZED SEARCH CV
# ---------------------------------

random_search = RandomizedSearchCV(

    estimator=model,

    param_distributions=
        parameters,

    n_iter=20,

    cv=5,

    scoring='r2',

    random_state=42,

    n_jobs=-1
)


# ---------------------------------
# 8. TRAIN + TUNE MODEL
# ---------------------------------

random_search.fit(
    X_train,
    y_train
)


# ---------------------------------
# 9. BEST PARAMETERS
# ---------------------------------

print(
    "Best Parameters:"
)

print(
    random_search.best_params_
)


# ---------------------------------
# 10. BEST MODEL
# ---------------------------------

best_model = (
    random_search.best_estimator_
)


# ---------------------------------
# 11. TRAINING PREDICTION
# ---------------------------------

train_pred = best_model.predict(
    X_train
)


# ---------------------------------
# 12. TESTING PREDICTION
# ---------------------------------

test_pred = best_model.predict(
    X_test
)







# ---------------------------------
# 13. TRAINING R2
# ---------------------------------

train_r2 = r2_score(
    y_train,
    train_pred
)

print(
    "\nTraining R2:",
    round(train_r2, 3)
)


# ---------------------------------
# 14. TESTING R2
# ---------------------------------

test_r2 = r2_score(
    y_test,
    test_pred
)

print(
    "Testing R2:",
    round(test_r2, 3)
)


# ---------------------------------
# 15. MAE
# ---------------------------------

mae = mean_absolute_error(
    y_test,
    test_pred
)

print(
    "MAE:",
    round(mae, 2)
)


# ---------------------------------
# 16. RMSE
# ---------------------------------

mse = mean_squared_error(
    y_test,
    test_pred
)

rmse = np.sqrt(mse)

print(
    "RMSE:",
    round(rmse, 2)
)


# ---------------------------------
# 17. FEATURE IMPORTANCE
# ---------------------------------

importance = pd.DataFrame({

    'Feature':
        X.columns,

    'Importance':
        best_model.feature_importances_
})


# ---------------------------------
# 18. SORT TOP DRIVERS
# ---------------------------------

importance = importance.sort_values(
    by='Importance',
    ascending=False
)


# ---------------------------------
# 19. DISPLAY TOP DRIVERS
# ---------------------------------

print(
    "\nTop Drivers of "
    "Carbon Intensity:"
)

print(importance)

