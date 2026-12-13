# R for Physics

*A Whirlwind Tour and a Deep Dive for Physics Students*, by Dave Rosenman.

A free book for physics students who want to use R. It is two books in one:

- **Part I, The Whole Picture**, is a weekend tour: installing R and RStudio,
  base R, the tidyverse, fitting lab data, simulating motion, a first look at
  the [orbitr](https://orbit-r.com) package, and lab reports in Quarto.
- **Parts II–VII** are a deep dive for physics majors, with an eye on graduate
  work: the language itself, data, measurement and uncertainty, computational
  physics (calculus, ODEs, linear algebra, quantum mechanics, Fourier analysis,
  PDEs, Monte Carlo, performance), papers and reproducible workflows, and R for
  users of MATLAB, Mathematica, and Python.

Read it at <https://rforphysics.daverosenman.com>.

## Building

The book is a [Quarto](https://quarto.org) book executed with R (4.3 or later;
it is built with R 4.6).

```r
install.packages(c(
  "tidyverse", "broom", "orbitr", "knitr", "rmarkdown",       # Part I
  "deSolve", "errors", "units", "constants", "quantities",    # deep dive
  "patchwork", "latex2exp", "pracma", "Ryacas", "R.matlab",
  "testthat", "bench", "Rcpp", "arrow"
))
```

```sh
quarto render          # builds the site into _book/
quarto preview         # live preview while editing
```

- `data/` holds the book's data sets. They are simulated (true physics plus
  measurement noise); `data-raw/make_data.R` regenerates them.
- `tools/check_chapter.R` runs one chapter's code without rendering the book:
  `Rscript tools/check_chapter.R numbers.qmd`.
- Results are cached in `_freeze/` (`freeze: auto`). Commit `_freeze/` after
  rendering: the GitHub Actions job publishes from the cache and has no R.
- The Rcpp examples in the "Making R Fast" chapter are shown but not run, so
  the book builds without a C++ compiler.

## License

Text: CC BY-NC-ND 4.0. Code and data: MIT. See `LICENSE.md`.
