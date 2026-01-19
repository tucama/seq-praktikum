import matplotlib.pyplot as plt 
import pandas as pd

file = "./prediction_cas_file.tab"

hist_data = pd.read_csv(file)
hist_data.hist()
plt.savefig("prediction_cas_hist.png")

