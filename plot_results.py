import os
import pandas as pd
import matplotlib
matplotlib.use('Agg') 
import matplotlib.pyplot as plt

# CONFIGURATION
INPUT_CSV = "MT25178_Part_D_CSV.csv"
OUT_CPU_TIME = "MT25178_Part_D_Plot_CPU_Time.png"
OUT_MEM_TIME = "MT25178_Part_D_Plot_Mem_Time.png"
OUT_MEM_USAGE = "MT25178_Part_D_Plot_Mem_Usage.png"
OUT_IO_TIME = "MT25178_Part_D_Plot_IO_Time.png"  # <--- NEW FILE

# 1. LOAD DATA
if not os.path.exists(INPUT_CSV):
    potential_path = os.path.join("MT25178_PA01", INPUT_CSV)
    if os.path.exists(potential_path):
        INPUT_CSV = potential_path
    else:
        print(f"❌ Error: Could not find '{INPUT_CSV}'.")
        exit(1)

try:
    df = pd.read_csv(INPUT_CSV, skipinitialspace=True)
    df.columns = df.columns.str.strip()
except Exception as e:
    print(f"❌ Error reading CSV: {e}")
    exit(1)

# 2. FILTER DATA
cpu_data = df[df['Workload'] == 'cpu']
mem_data = df[df['Workload'] == 'mem']
io_data = df[df['Workload'] == 'io']  # <--- NEW FILTER

# 3. PLOTTING FUNCTION
def plot_metric(data, y_col, title, y_label, filename):
    if data.empty:
        print(f"⚠️  Skipping plot '{filename}': No data found.")
        return

    plt.figure(figsize=(10, 6))
    
    progA = data[data['Program'].str.contains("programA", case=False)]
    progB = data[data['Program'].str.contains("programB", case=False)]
    
    if progA.empty and progB.empty:
        print(f"⚠️  Warning: No program data found in {filename}.")
        return

    plt.plot(progA['Workers'], progA[y_col], marker='o', label='Processes (Fork)', color='blue', linewidth=2)
    plt.plot(progB['Workers'], progB[y_col], marker='s', label='Threads (Pthread)', color='red', linestyle='--', linewidth=2)
    
    plt.title(title, fontsize=14)
    plt.xlabel('Number of Workers', fontsize=12)
    plt.ylabel(y_label, fontsize=12)
    plt.legend()
    plt.grid(True, linestyle=':', alpha=0.7)
    plt.tight_layout()
    
    plt.savefig(filename)
    print(f"✅ Saved plot: {filename}")
    plt.close()

# 4. GENERATE PLOTS
plot_metric(cpu_data, 'Real_Time(s)', 'Execution Time vs Workers (CPU Task)', 'Time (seconds)', OUT_CPU_TIME)
plot_metric(mem_data, 'Real_Time(s)', 'Execution Time vs Workers (Mem Task)', 'Time (seconds)', OUT_MEM_TIME)
plot_metric(mem_data, 'Mem_Usage(%)', 'Memory Usage vs Workers (Mem Task)', 'Memory Usage (%)', OUT_MEM_USAGE)

# <--- NEW CALL
plot_metric(io_data, 'Real_Time(s)', 'Execution Time vs Workers (I/O Task)', 'Time (seconds)', OUT_IO_TIME)
