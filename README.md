# rk.forcats: forcats Tools for RKWard

![Version](https://img.shields.io/badge/Version-0.2.1-blue.svg)
[![License: GPL v3](https://img.shields.io/badge/License-GPL%20v3-blue.svg)](https://www.gnu.org/licenses/gpl-3.0)
![RKWard](https://img.shields.io/badge/Platform-RKWard-green)
[![R Linter](https://github.com/AlfCano/rk.forcats/actions/workflows/lintr.yml/badge.svg)](https://github.com/AlfCano/rk.forcats/actions/workflows/lintr.yml)
![AI Gemini](https://img.shields.io/badge/AI-Gemini-4285F4?logo=googlegemini&logoColor=white)


This package provides a suite of RKWard plugins that create a graphical user interface for common and powerful functions from the popular `forcats` R package. It is designed to make factor manipulation—a common but often tedious task in R—more accessible and intuitive for RKWard users.

The plugins are designed to seamlessly handle factors that are standalone vectors, columns in a data frame, or even columns inside complex list objects (like those from the `survey` package).

---

## 🚀 What's New in Version 0.2.1

*   **Live Data Preview (`mode = "data"`):** Added an interactive **Preview** button across all five factor manipulation plugins (`Reorder by Property`, `Reorder by Other Variable`, `Manually Relevel`, `Shift or Shuffle Levels`, and `Drop Unused Levels`).
*   **Full-Data Accuracy with Fast Display:** Factor operations (`fct_infreq()`, `fct_reorder()`, `fct_drop()`, etc.) are computed across the entire dataset first—preserving accurate frequencies and level ordering—before slicing the preview to the first 50 rows of the relevant columns.
*   **Dual-Mode Previews:** Supports both multi-column `data.frame` batch previews (displaying original and suffixed columns side by side) and standalone vector previews.

## 🚀 What's New in Version 0.2.0

*   **Batch Data Frame Processing:** All five plugins now accept multiple factor columns (`multi = TRUE`) from a `data.frame` simultaneously, exporting a complete `data.frame` with either new suffixed columns or in-place overwrites (when the suffix field is left blank).
*   **Auto-Focus Variable Selector:** Selecting an optional `Data Frame` automatically filters the left variable browser to show only its columns.
*   **Single-Vector Mode Preserved:** Leaving the `Data Frame` slot empty maintains direct standalone vector mode.
*   **Menu Hierarchy Fix:** Standardized plugin registration under RKWard's lowercase `"data"` hierarchy.

---

## Features / Included Plugins

This package installs a new submenu in RKWard: **Data > Factor Tools (forcats)**, which contains the following five plugins:

*   **Reorder by Property:** Provides a simple interface for the most common reordering functions.
    *   `fct_infreq()`: Reorder by the frequency of each level.
    *   `fct_inorder()`: Reorder by the order in which levels first appear.
    *   `fct_inseq()`: Reorder by the numeric value of the levels.
    *   `fct_rev()`: Reverse the order of the levels.

*   **Reorder by Other Variable:** Reorders a factor based on the values of another variable.
    *   `fct_reorder()`: Reorder a factor by one other variable.
    *   `fct_reorder2()`: Reorder a factor by two other variables.

*   **Manually Relevel:** Provides an input field to specify exactly which levels should be moved to the front.
    *   `fct_relevel()`

*   **Shift or Shuffle Levels:** Provides tools for non-sorted reordering.
    *   `fct_shift()`: Cycle the order of levels by a set number of positions.
    *   `fct_shuffle()`: Randomize the order of the levels.

*   **Drop Unused Levels:** A utility to remove factor levels that are not present in the data.
    *   `fct_drop()`
    
## 🌍 Internationalization

The interface is fully localized to match your RKWard language settings:

*   🇺🇸 **English** (Default)
*   🇪🇸 **Spanish** (`es`)
*   🇫🇷 **French** (`fr`)
*   🇩🇪 **German** (`de`)
*   🇧🇷 **Portuguese** (Brazil) (`pt_BR`)

## Requirements

1.  A working installation of **RKWard**.
2.  The R package **`forcats`**. If you do not have it, install it from the R console:
    ```R
    install.packages("forcats")
    ```
3.  The R package **`remotes`** is required for installation from the source code.
    ```R
    install.packages("remotes")
    ```

## Installation

To install the `rk.forcats` plugin package, you need the source code (e.g., by downloading it from GitHub).

1.  Open R in RKWard.
2.  Run the following commands in the R console:

```R
local({
## Preparar
require(remotes)
## Computar
  install_github(
    repo="AlfCano/rk.forcats"
  )
## Imprimir el resultado
rk.header ("Resultados de Instalar desde git")
})
```
    
3.  Restart RKWard to ensure the new menu items appear correctly.

## Usage

Once installed, all plugins can be found under the **Data > Factor Tools (forcats)** menu in RKWard. Each dialog supports two modes:

*   **Batch Mode (Data Frame + Auto-Focus):** Select a `data.frame` in the **Data Frame** slot to auto-focus the selector, pick one or more factor columns, and optionally define a column suffix (or leave it blank to overwrite columns inside the saved `data.frame`).
*   **Single-Vector Mode:** Leave **Data Frame** empty and select a standalone factor vector directly.

### Example: Batch Reordering by Frequency

1.  Load the `forcats` library and its example dataset into your R workspace:
    ```R
    library(forcats)
    data(gss_cat)
    ```
2.  Navigate to **Data > Factor Tools (forcats) > Reorder by Property**.
3.  In **Data Frame (Optional, for Batch & Auto-Focus)**, select `gss_cat`. The variable selector on the left will automatically filter to `gss_cat`'s columns.
4.  In **Factor variable(s) or vector**, select both `race` and `marital`.
5.  In **Reordering Method**, ensure **"By frequency"** is selected.
6.  In **New column suffix**, enter `_freq` (or leave blank to overwrite `race` and `marital` in the output data frame).
7.  Click **Preview** to verify the first 50 rows of `race_freq` and `marital_freq`, then keep `factor.reordered` in **Save result as** (or customize the name) and click **Submit**.

A new data frame (`factor.reordered`) will be created containing `race_freq` and `marital_freq`. Running `levels(factor.reordered$race_freq)` will show `"White"`, `"Black"`, and `"Other"` ordered by frequency rather than alphabetically.

## Author

Alfonso Cano Robles (alfonso.cano@correo.buap.mx)

Assisted by Gemini, a large language model from Google.
