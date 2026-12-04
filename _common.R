# Shared setup, sourced (invisibly) at the top of every chapter.
# It deliberately does NOT load any packages: the book teaches library(),
# so each chapter loads what it uses in code the reader can see.

if (requireNamespace("ggplot2", quietly = TRUE)) {
  ggplot2::theme_set(ggplot2::theme_minimal(base_size = 11))
}

options(dplyr.summarise.inform = FALSE, pillar.width = 76, width = 76)

knitr::opts_chunk$set(
  fig.align = "center",
  out.width = "90%",
  collapse  = TRUE,
  comment   = "#>"
)
