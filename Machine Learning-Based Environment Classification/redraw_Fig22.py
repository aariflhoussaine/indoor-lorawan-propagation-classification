# Redraws Fig22 (F1-macro vs median latency, all classifiers) from the CSV written by the notebook.
# Run from this folder: python redraw_Fig22.py
import pandas as pd, matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
plt.rcParams.update({"figure.dpi":150,"figure.facecolor":"white","axes.facecolor":"white",
 "axes.grid":True,"grid.alpha":0.3,"grid.linestyle":"--","axes.spines.top":False,
 "axes.spines.right":False,"font.size":10,"axes.titlesize":11,"axes.titleweight":"bold"})
PALETTE_FAMILIES={"Linear":"#378ADD","Trees":"#BA7517","Ensembles":"#1D9E75","Kernel (SVM)":"#D85A30",
 "Instance-based":"#7F77DD","Bayesian":"#D4537E","Neural Networks":"#888780"}
df=pd.read_csv("resultats_machine_learning/Table_LatencyAllModels.csv").sort_values("F1_macro",ascending=False)
LABEL_OFFSETS={"XGBoost":(10,30),"CatBoost":(-30,30),"LightGBM":(30,22),"Gradient Boosting":(20,-34),
 "MLP":(-6,30),"Decision Tree":(-8,-30),"Random Forest":(16,30),"Extra Trees":(8,-32),
 "KNN":(-30,-22),"SVM (RBF)":(10,6),"Nu-SVC":(10,6),"SVM (Poly)":(10,6),"AdaBoost":(-14,-18),
 "SGD Classifier":(-10,26),"LDA":(34,26),"Logistic Regression":(34,-22),"QDA":(34,8),"Gaussian NB":(34,-8)}
fig,ax=plt.subplots(figsize=(9,6.4))
for fam in df["Family"].unique():
    m=df["Family"]==fam
    ax.scatter(df.loc[m,"Median_latency_ms"],df.loc[m,"F1_macro"],label=fam,s=60,edgecolor="#444441",
               linewidth=0.6,color=PALETTE_FAMILIES.get(fam,"#888780"),zorder=3)
for _,r in df.iterrows():
    dx,dy=LABEL_OFFSETS.get(r["Classifier"],(6,4))
    ax.annotate(r["Classifier"],(r["Median_latency_ms"],r["F1_macro"]),xytext=(dx,dy),
                textcoords="offset points",fontsize=7.5,ha="left" if dx>=0 else "right",va="center",
                arrowprops=dict(arrowstyle="-",color="#888780",lw=0.6,shrinkA=0,shrinkB=3),zorder=4)
ax.set_xscale("log")
lo,hi=df["Median_latency_ms"].min(),df["Median_latency_ms"].max()
ax.set_xlim(lo/3,hi*8)
ax.set_ylim(df["F1_macro"].min()-0.03, df["F1_macro"].max()+0.05)
ax.set_xlabel("Median single-packet inference latency (ms, log scale)")
ax.set_ylabel("F1-macro")
ax.grid(alpha=0.3,ls="--"); ax.spines[["top","right"]].set_visible(False)
ax.legend(fontsize=8,loc="lower right")
plt.tight_layout(); plt.savefig("resultats_machine_learning/Fig22.pdf",bbox_inches="tight")
