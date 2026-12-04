# R for Physics

*A Whirlwind Tour of R for Physics Students*, by Dave Rosenman.

A short, free book for physics undergraduates who have never used R:
installing R and RStudio, base R, the tidyverse, fitting lab data, simulating
motion, and a first look at the [orbitr](https://orbit-r.com) package.

Read it at <https://rforphysics.daverosenman.com>.

## Building

The book is a [Quarto](https://quarto.org) book executed with R.

```r
install.packages(c("tidyverse", "broom", "orbitr", "knitr", "rmarkdown"))
```

```sh
quarto render          # builds the site into _book/
quarto preview         # live preview while editing
```

- `data/` holds the two small lab data sets the chapters use. They are
  simulated; `data-raw/make_data.R` regenerates them.
- `tools/check_chapter.R` runs one chapter's code without rendering the book:
  `Rscript tools/check_chapter.R 03-vectors.qmd`.
- Results are cached in `_freeze/` (`freeze: auto`). Commit `_freeze/` after
  rendering: the GitHub Actions job publishes from the cache and has no R.

## License

Text: CC BY-NC-ND 4.0. Code and data: MIT. See `LICENSE.md`.
