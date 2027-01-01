# Builds the site's theme files from the frontier fork of bslib
# (private repository brassbe1982/bslib, version 0.12.0.9016 or later).
#
#   remotes::install_github("brassbe1982/bslib")
#   Rscript tools/build_theme.R          # run from the repository root
#
# Writes html/frontier-light.scss and html/frontier-dark.scss, the theme's two
# font families in files/fonts/, and the contour drawings in files/images/.
# Run it only to change the theme: the files are committed, so rendering the
# site needs Quarto alone.

library(bslib)
stopifnot(packageVersion("bslib") >= "0.12.0.9016")

theme <- bs_theme_frontier(
  primary    = "#1A3A5C",   # navy of the current site
  secondary  = "#4A5A6B",
  info       = "#1A7AAD",
  warning    = "#E0A526",   # gold accent
  style      = "editorial", # serif headings (Source Serif 4), Inter for text
  type_scale = "major-third",
  motion     = "calm"
)
files <- bs_theme_export_quarto(theme, "html", "frontier")

# Quarto sets its own border color and radii after the theme's: put the
# frontier values back as custom properties
for (f in files) {
  x <- readLines(f)
  value <- function(v) sub(sprintf("^\\$%s: (.*) !default;$", v), "\\1", grep(sprintf("^\\$%s: ", v), x, value = TRUE))
  vars <- c("border-color", "border-radius-sm", "border-radius", "border-radius-lg", "border-radius-xl")
  con <- file(f, "wb")
  writeLines(c(x, "", ":root {", sprintf("  --bs-%s: %s;", vars, vapply(vars, value, "")), "}"), con)
  close(con)
}

# Fonts shipped with the fork (SIL Open Font License) -------------------------
from <- system.file("fonts", "frontier", package = "bslib")
for (family in c("inter", "source-serif-4")) {
  to <- file.path("files", "fonts", family)
  dir.create(to, recursive = TRUE, showWarnings = FALSE)
  file.copy(list.files(file.path(from, family), full.names = TRUE), to, overwrite = TRUE)
}

# Contours of bivariate copula densities with standard normal margins ---------
copula <- list(
  gaussian = function(u, v, r = 0.6) {
    x <- qnorm(u); y <- qnorm(v)
    exp(-(r^2 * (x^2 + y^2) - 2 * r * x * y) / (2 * (1 - r^2))) / sqrt(1 - r^2)
  },
  student = function(u, v, r = 0.35, nu = 2.5) {
    x <- qt(u, nu); y <- qt(v, nu)
    gamma((nu + 2) / 2) * gamma(nu / 2) / gamma((nu + 1) / 2)^2 / sqrt(1 - r^2) *
      (1 + (x^2 + y^2 - 2 * r * x * y) / (nu * (1 - r^2)))^(-(nu + 2) / 2) /
      ((1 + x^2 / nu) * (1 + y^2 / nu))^(-(nu + 1) / 2)
  },
  clayton = function(u, v, a = 1.8) {
    (1 + a) * (u * v)^(-1 - a) * (u^-a + v^-a - 1)^(-2 - 1 / a)
  },
  gumbel = function(u, v, a = 1.9) {
    lu <- -log(u); lv <- -log(v); s <- (lu^a + lv^a)^(1 / a)
    exp(-s) / (u * v) * (lu * lv)^(a - 1) * s^(1 - 2 * a) * (s + a - 1)
  },
  frank = function(u, v, a = 6) {
    a * (1 - exp(-a)) * exp(-a * (u + v)) /
      ((1 - exp(-a)) - (1 - exp(-a * u)) * (1 - exp(-a * v)))^2
  }
)
copula$joe <- function(u, v, a = 2.4) {
  p <- (1 - u)^a; q <- (1 - v)^a; s <- p + q - p * q
  s^(1 / a - 2) * (1 - u)^(a - 1) * (1 - v)^(a - 1) * (a - 1 + s)
}

contour_paths <- function(family, size, span = 3.1, levels, n = 181) {
  z <- seq(-span, span, length.out = n)
  dens <- outer(z, z, function(x, y) copula[[family]](pnorm(x), pnorm(y)) * dnorm(x) * dnorm(y))
  px <- function(v) (v + span) / (2 * span) * size
  vapply(grDevices::contourLines(z, z, dens, levels = levels), function(l) {
    keep <- unique(c(seq(1, length(l$x), by = 2), length(l$x)))
    sprintf("M%s", paste(sprintf("%.1f %.1f", px(l$x[keep]), size - px(l$y[keep])), collapse = "L"))
  }, character(1))
}
levels <- c(0.002, 0.005, 0.01, 0.02, 0.035, 0.055, 0.08, 0.11, 0.145, 0.18, 0.22, 0.27)

write_svg <- function(file, lines) {
  con <- file(file, "wb"); on.exit(close(con)); writeLines(lines, con)
}
# Hero drawing: a Gumbel copula, behind the portrait
p <- contour_paths("gumbel", 1000, span = 3.3, levels = levels)
write_svg("files/images/contours-hero.svg", c(
  '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1000 1000" fill="none" stroke="#E0A526" stroke-width="1.6">',
  sprintf('<path d="%s" stroke-opacity="%.2f"/>', p, seq(0.25, 0.85, length.out = length(p))), "</svg>"))

# One cover per post: a different copula family and ground for each
covers <- list(
  "vaccine-innovation"      = c("frank",    "#1E5B57", "#BFE3DC"),
  "entrepreneurial-finance" = c("joe",      "#5A2E3F", "#F0C9CF"),
  "digital-payment"         = c("gaussian", "#1A3A5C", "#E0A526"),
  "ml-business"             = c("student",  "#3B3566", "#CFC8F2"),
  "fintech-africa"          = c("clayton",  "#7A4A12", "#F6D391"),
  "green-tech"              = c("gumbel",   "#28502F", "#C5E3B6")
)
dir.create("files/images/covers", showWarnings = FALSE)
for (nm in names(covers)) {
  cv <- covers[[nm]]
  p <- contour_paths(cv[1], 1100, levels = levels)
  write_svg(sprintf("files/images/covers/%s.svg", nm), c(
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 800 420" width="800" height="420">',
    sprintf('<rect width="800" height="420" fill="%s"/>', cv[2]),
    sprintf('<g transform="translate(-150 -340)" fill="none" stroke="%s" stroke-width="2">', cv[3]),
    sprintf('<path d="%s" stroke-opacity="%.2f"/>', p, seq(0.3, 0.95, length.out = length(p))), "</g></svg>"))
}
