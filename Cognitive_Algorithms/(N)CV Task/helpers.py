# SOLUTIONS FOR (*)-EXERCISES

# TASK 2.1
# krr = KernelRidge(kernel="rbf")
# param_grid = {
#    "alpha": [0.1, 1, 10],
#    "gamma": [1/2/0.1, 1/2/1, 1/2/10]
# }

# TASK 2.2
# 1.1
# outer_CV = KFold(n_splits=k, shuffle=True, random_state=trial)

# 1.2
# grid_search = GridSearchCV(estimator=krr, param_grid=param_grid, cv=outer_CV, scoring="neg_mean_squared_error")

# 2.2.2
# inner_CV = KFold(n_splits=k, shuffle=True, random_state=trial)
# grid_search = GridSearchCV(estimator=krr, param_grid=param_grid, cv=inner_CV, scoring="neg_mean_squared_error")



# USED HELPER FUNCTIONS
