# r_env.R - helper functions for a project-specific, reproducible R environment
# Pattern inspired by Notilyze "R in SAS Viya: PROC R, Standalone R and SWAT".
# Goal: a project library + renv.lock that does NOT depend on which packages the
# SAS administrator installed in the shared R library.
# Usage (start of EVERY PROC R block, and again after PROC R RESTART):
#   source(symget("r_scripts")); load_env(symget("r_env_path"))

.ppm_repo <- function() {
  # Posit Package Manager provides prebuilt Linux binaries; override with R_PPM_URL
  # (e.g. an internal mirror) if the server has no internet access.
  Sys.getenv("R_PPM_URL", "https://packagemanager.posit.co/cran/latest")
}

.need_renv <- function() {
  if (!requireNamespace("renv", quietly = TRUE)) {
    stop("Package 'renv' is not available. Ask the administrator to add it to the shared library, ",
         "or install it once into a personal library with install.packages('renv').")
  }
}

create_r_env <- function(path) {            # run once per project
  .need_renv()
  dir.create(path, recursive = TRUE, showWarnings = FALSE)
  options(repos = c(CRAN = .ppm_repo()))
  renv::init(project = path, bare = TRUE, restart = FALSE, load = FALSE)
  message("R environment created in ", path)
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
  cat("Library path:", paste(.libPaths(), collapse = "\n              "), "\n")
  proj <- Sys.getenv("RENV_PROJECT")
  cat("renv project:", if (nzchar(proj)) proj else "(none loaded)", "\n")
}
