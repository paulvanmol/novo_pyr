# r_env.R - helper functions for a project-specific, reproducible R environment
# Pattern inspired by Notilyze "R in SAS Viya: PROC R, Standalone R and SWAT".
# Goal: a project library + renv.lock that does NOT depend on which packages the
# SAS administrator installed in the shared R library.
#
# renv itself is bootstrapped into a PERSONAL library in $HOME if the shared
# library does not contain it - no administrator action needed.
#
# Usage (start of EVERY PROC R block, and again after PROC R RESTART):
#   source(symget("r_scripts")); load_env(symget("r_env_path"))

.ppm_repo <- function() {
  # Posit Package Manager; override with R_PPM_URL (e.g. an internal mirror)
  # when the server has no internet access.
  Sys.getenv("R_PPM_URL", "https://packagemanager.posit.co/cran/latest")
}

.user_lib <- function() {
  # Personal library per R minor version, e.g. ~/R/library/4.4
  v <- paste(R.version$major, sub("\\..*$", "", R.version$minor), sep = ".")
  file.path(Sys.getenv("HOME"), "R", "library", v)
}

.need_renv <- function() {
  ulib <- .user_lib()
  if (dir.exists(ulib) && !(ulib %in% .libPaths())) .libPaths(c(ulib, .libPaths()))
  if (requireNamespace("renv", quietly = TRUE)) return(invisible(TRUE))

  message("renv not found - installing it into personal library ", ulib)
  dir.create(ulib, recursive = TRUE, showWarnings = FALSE)
  .libPaths(c(ulib, .libPaths()))
  ok <- tryCatch({
    utils::install.packages("renv", lib = ulib, repos = c(CRAN = .ppm_repo()),
                            quiet = TRUE)
    requireNamespace("renv", quietly = TRUE)
  }, error = function(e) { message("Install failed: ", conditionMessage(e)); FALSE })

  if (!ok) stop("Could not install 'renv' from ", .ppm_repo(),
                ". Check outbound access or set R_PPM_URL to an internal mirror, ",
                "or ask the administrator to add renv to the shared library.")
  message("renv ", as.character(utils::packageVersion("renv")), " installed in ", ulib)
  invisible(TRUE)
}

create_r_env <- function(path) {            # run once per project
  .need_renv()
  dir.create(path, recursive = TRUE, showWarnings = FALSE)
  options(repos = c(CRAN = .ppm_repo()))
  if (file.exists(file.path(path, "renv.lock")) || dir.exists(file.path(path, "renv"))) {
    message("R environment already exists - left unchanged: ", path)
  } else {
    renv::init(project = path, bare = TRUE, restart = FALSE, load = FALSE)
    message("R environment created in ", path)
  }
  invisible(path)
}

load_env <- function(path) {                # every PROC R block
  .need_renv()
  options(repos = c(CRAN = .ppm_repo()))
  renv::load(project = path, quiet = TRUE)
  if (file.exists(file.path(path, "renv.lock"))) renv::restore(project = path, prompt = FALSE)
  invisible(.libPaths())
}

install_and_lock <- function(path, packages) {   # add packages + update renv.lock
  load_env(path)
  missing <- setdiff(packages, rownames(installed.packages(lib.loc = .libPaths()[1])))
  if (length(missing)) renv::install(missing, project = path, prompt = FALSE)
  renv::snapshot(project = path, packages = unique(c(packages, "renv")), prompt = FALSE)
  invisible(missing)
}

remove_env <- function(path) {
  unlink(path, recursive = TRUE)
  message("Removed ", path)
}

r_env_status <- function() {
  cat("R version   :", R.version.string, "\n")
  cat("Repository  :", getOption("repos")[["CRAN"]], "\n")
  cat("renv        :", if (requireNamespace("renv", quietly = TRUE))
        as.character(utils::packageVersion("renv")) else "(not available)", "\n")
  cat("Library path:", paste(.libPaths(), collapse = "\n              "), "\n")
  proj <- Sys.getenv("RENV_PROJECT")
  cat("renv project:", if (nzchar(proj)) proj else "(none loaded)", "\n")
}

