# Hmisc

[한국어](README.ko.md)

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

<!-- fork-validation: start -->
## Original vs. modified validation

Same inputs in separate R processes on a Ryzen 5 5600 with R 4.1.2. Synthetic inputs use seed 20261203. Timings are medians of three elapsed calls after one warm-up, in milliseconds. CPU worker counts are shown in the column headings. Extremely short timings are sensitive to call overhead.

Times cover the original R rcorr wrapper linked to each compiled Fortran kernel. The host ran R 4.1.2, so Hmisc's full package (which requires R 4.2+) was outside this check.

| Input | Original 1 | Modified 1 | Modified 8 | Result |
| --- | ---: | ---: | ---: | --- |
| swiss, 47 x 6, Pearson | 0.182 | 0.247 | 0.573 | Identical |
| 700 x 96, 5% NA, Pearson | 29.86 | 22.43 | 6.310 | Identical |
| 1200 x 128, integer ties and 10% NA, Spearman | 965.14 | 965.03 | 163.51 | Identical |

Results matched in all 3 cases. Equality checks cover return values, attributes and warning messages. Numeric comparisons allow a relative tolerance of 1e-12 when values are not identical.
<!-- fork-validation: end -->

## Expanded optimization

Complete columns reuse their ranks, means and sums of squares. Incomplete pairs retain pairwise deletion. With eight threads, the 1,600 × 160 complete Spearman case went from 339.3 ms to 10.3 ms. Verified with the full package installed on R 4.4.3.

[Project benchmarks](https://github.com/ACORN0415/r-package-performance#expanded-validation)
