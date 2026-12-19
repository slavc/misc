#!/usr/bin/python3
#
# Plot column(s) of CSV file(s).
#

import sys
import getopt

import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import scipy

PLOT_TYPE_LINE = 'l'
PLOT_TYPE_BOXPLOT = 'b'
PLOT_TYPE_HISTOGRAM = 'h'
PLOT_TYPE_KDE = 'k'
PLOT_TYPE_DISTRIBUTION = 'd'
PLOT_TYPE_ECDF = 'e'
PLOT_TYPE_VIOLIN = 'v'

def process_args(args):
    loaded_files = {}
    planned_plots = []
    prev_path = None

    for i in range(0, len(args), 2):
        path = args[i]
        df = None

        if path == '%%': # same file as previous
            path = prev_path
            df = loaded_files[path]
        else:
            df = pd.read_csv(path)
            loaded_files[path] = df
            prev_path = path

        col_idx = int(args[i+1])
        col = df.iloc[:, col_idx]

        planned_plots.append({
            'path': path,
            'col_idx': col_idx,
            'data': col
        })

    return planned_plots

def plot_lines(args):
    planned_plots = process_args(args)
    for p in planned_plots:
        plt.plot(p['data'])
    plt.grid(True)
    plt.show()

def plot_boxplots(args):
    planned_plots = process_args(args)

    fig, ax = plt.subplots()
    ax.boxplot([x['data'] for x in planned_plots])

    plt.grid(True)
    plt.show()

def plot_histograms(args, n_bins=30):
    planned_plots = process_args(args)
    for p in planned_plots:
        plt.hist(p['data'], bins=n_bins, alpha=0.5)

    plt.show()

def plot_kde(args, n_bins):
    planned_plots = process_args(args)

    for p in planned_plots:
        data = p['data']
        kde = scipy.stats.gaussian_kde(data)
        x_vals = np.linspace(min(data), max(data), 200)

        plt.hist(data, bins=n_bins, density=True, alpha=0.4)
        plt.plot(x_vals, kde(x_vals), linewidth=2)

    plt.grid(True)
    plt.show()

def plot_distribution(args, n_bins):
    planned_plots = process_args(args)

    for p in planned_plots:
        data = p['data']
        mu, sigma = np.mean(data), np.std(data)

        plt.hist(
            data,
            bins=n_bins,
            density=True,
            alpha=0.6
        )

        # 4. Generate points and plot the fitted normal distribution curve
        x = np.linspace(min(data), max(data), 1000)
        plt.plot(
            x,
            scipy.stats.norm.pdf(x, mu, sigma),
            linewidth=2,
            #label=f"Normal Fit ($\mu$={mu:.2f}, $\sigma$={sigma:.2f})",
        )

    plt.title("Normal Distribution of Data")
    plt.xlabel("Value")
    plt.ylabel("Density")
    plt.legend()
    plt.grid(alpha=0.3)
    plt.show()

def plot_ecdf(args):
    planned_plots = process_args(args)

    for p in planned_plots:
        data = p['data']
        plt.ecdf(data)
    plt.title('Empirical Cumulative Distribution (ECDF)')
    plt.xlabel('Value')
    plt.ylabel('Cumulative Probability')
    plt.grid(True, linestyle='--', alpha=0.6)
    plt.show()

def plot_violin(args):
    planned_plots = process_args(args)

    for p in planned_plots:
        plt.violinplot(p['data'], showmedians=True)

    plt.grid(True, linestyle='--', alpha=0.6)
    plt.show()

def main():
    plot_type = 'l' # line
    n_bins = 30

    opts, args = getopt.getopt(sys.argv[1:], 'ht:b:', ['help', 'type', 'bins'])

    for opt, val in opts:
        if opt in ('-t', '--type'):
            plot_type = val
        elif opt in ('-b', '--bins'):
             n_bins = int(val)
        elif opt in ('-h', '--help'):
            usage()
            sys.exit(0)

    if plot_type == PLOT_TYPE_LINE:
        plot_lines(args)
    elif plot_type == PLOT_TYPE_BOXPLOT:
        plot_boxplots(args)
    elif plot_type == PLOT_TYPE_HISTOGRAM:
        plot_histograms(args, n_bins)
    elif plot_type == PLOT_TYPE_KDE:
        plot_kde(args, n_bins)
    elif plot_type == PLOT_TYPE_DISTRIBUTION:
        plot_distribution(args, n_bins)
    elif plot_type == PLOT_TYPE_ECDF:
        plot_ecdf(args)
    elif plot_type == PLOT_TYPE_VIOLIN:
        plot_violin(args)

def usage():
    print('usage: plot.py [-t <plot_type>] [-b <n_bins>] <csvfile1> <col_idx1> [<csvfile2> <col_idx2> | %% <col_idx3> ...]')
    print('    <plot_type> - is one of "l" (line plot), "b" (box plot), "h" (histogram), "k" (Gaussian KDE), "d" (normal distribution), "e" (ECDF), "v" (violin).')
    print('    <n_bins>    - number of bins, relevant only for histograms.')
    print('    <csvfileX>  - path to a CSV file.')
    print('    <col_idxX>  - index of a column to plot.')
    print('    %%          - short hand for "same file as previous".')

if __name__ == '__main__':
    main()
