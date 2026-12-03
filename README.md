# Hmisc

## Performance work in this fork

Based on the CRAN Git mirror of Hmisc 5.3-1. Set `OMP_NUM_THREADS=8` before starting R with an OpenMP-enabled build. The R wrapper and Fortran kernel were tested separately because the benchmark host ran R 4.1.2 and this package requires R 4.2 or later.

**Benchmark.** Spearman, 2,000 rows and 192 variables. Warm elapsed time was measured three times on a
Ryzen 5 5600 host. Median time went from 4.234 s to 0.5816 s
with 8 worker(s) in the measured configuration.

```sh
git clone --branch rcorr-openmp https://github.com/ACORN0415/Hmisc.git
cd Hmisc
R CMD INSTALL .
```

Hmisc
=====

Harrell Miscellaneous

Current Goals
=============
* Continue to refine the summaryX class of functions that replace tables with graphics
   * See also bpplotM and tabulr
* See https://hbiostat.org/R/Hmisc/summaryFuns.pdf

Web Sites
=============
* Overall: https://hbiostat.org/R/Hmisc
* CRAN: http://cran.r-project.org/web/packages/Hmisc
* Changelog: https://github.com/harrelfe/Hmisc/commits/master

To Do
=====
* Consider using the haven package for importing SAS, Stata, and SPSS files; haven stores labels as the label attribute of each variable as does Hmisc; it converts date and time variables automatically and allows one to specify a format catalog along with the primary dataset
* See if the readstata13 package has advantages over the foreign package for Stata file import
* Consider creating xl.get using the readxl package to read .xls and .xlsx Excel files
* In impute.transcan, sense if a variable in data is not a factor whereas it was treated as a factor during aregImpute; it should be converted to factor before the line v[sub] <- ... levels(as.integer...)) is run

