##' Dequeue package for (potentially parallel) reverse-dependency check
##'
##' This function consumes previously enqueued jobs for reverse dependency checks.
##' It is set up in such a way that multiple distinct and independent process can
##' run checks in parallel without effecting each other. If the underlying queue
##' file is on a network drive, this should may also work across multiple machines.
##' @title Dequeue and run reverse-dependency checks, possibly in parallel
##' @param package A character variable denoting a package
##' @param directory A character variable denoting a directory for the queuefile
##' @param exclude An optional character variable denoting an exclusion set csv file
##' @param date Optional character variable describing a date (as part of the queue
##' file, default is current date.
##' @param skipexclude A boolean switch whether to skip exclusion list, default is
##' \sQuote{FALSE}
##' @return A queue is create as a side effect, its elements are returned invisibly
##' in verbose mode only.
##' @author Dirk Eddelbuettel
dequeueJobs <- function(package, directory, exclude = NULL, date = format(Sys.Date()),
                        skipexclude = FALSE) {

    runSanityChecks()                       # (currently) checks (only) for xvfb-run-safe

    ## setting repos now in local/setup.R

    db <- getQueueFile(package=package, path=directory, date=date)
    q <- ensure_queue("jobs", db = db)
    meta <- dbGetQueryWrapped(db, "select * from metadata")

    pid <- Sys.getpid()
    hostname <- Sys.info()[["nodename"]]
    wd <- cwd <- getwd()
    debug <- verbose <- FALSE
    env <- character()

    if (!is.null(cfg <- getConfig())) {
        if ("setup" %in% names(cfg) && nzchar(cfg$setup)) source(cfg$setup)
        if ("workdir" %in% names(cfg)) {
            wd <- cfg$workdir
            if (!dir.exists(wd)) {
                dir.create(wd, recursive = TRUE, showWarnings = FALSE)
            }
        }
        if ("libdir" %in% names(cfg)) {
            ## setting the environment variable works with littler, but not with RScript
            fullLibDir <- normalizePath(cfg$libdir, mustWork = FALSE)
            Sys.setenv("R_LIBS_USER"=fullLibDir)
            if (!dir.exists(fullLibDir)) {
                dir.create(fullLibDir, recursive = TRUE, showWarnings = FALSE)
            }
            env <- paste0("R_LIBS=\"", fullLibDir, "\"")
        }
        if ("verbose" %in% names(cfg)) verbose <- cfg$verbose == "true"
        if ("debug" %in% names(cfg)) debug <- cfg$debug == "true"
    }

    good <- bad <- skipped <- 0
    exclset <- if (!is.null(exclude) && !skipexclude) getExclusionSet(exclude) else character()
    if (verbose) print(exclset)

    cat("## Reverse depends check of", blue(meta[1,"package"]), blue(meta[1,"version"]), "\n")

    ## work down messages, if any
    while (!is.null(msg <- try_consume(q))) {
        starttime <- Sys.time()
        if (debug) print(msg)

        cat(msg$message, "started at", format(starttime), "")

        tok <- strsplit(msg$message, "_")[[1]]      # now have package and version in tok[1:2]
        pkgfile <- paste0(msg$message, ".tar.gz")

        if (tok[1] %in% exclset) {
            rc <- 2

        } else {

            ## deal with exclusion set here or in enqueue ?
            setwd(wd)
            on.exit(setwd(cwd), add = TRUE)

            if (file.exists(pkgfile)) {
                if (verbose) cat("Seeing file", pkgfile, "\n")
            } else {
                dl <- download.packages(tok[1], ".", quiet=TRUE)
                if (is.null(dl)) {
                    cat("Error downloading ", pkgfile, " so skipping\n")
                    rc <- 2
                    pkgfile <- NULL
                } else {
                    pkgfile <- basename(dl[,2])
                    if (verbose) cat("Downloaded ", pkgfile, "\n")
                }
            }

            if (!is.null(pkgfile)) {
                cmd <- "R"
                args <- c("CMD", "check", "--no-manual", "--no-vignettes", pkgfile)
                if (.pkgenv[["xvfb"]] != "") {
                    splits <- strsplit(.pkgenv[["xvfb"]], " ")[[1]]
                    args <- c(splits[-1], cmd, args)
                    cmd <- splits[1]
                }
                logfile <- paste0(pkgfile, ".log")
                if (debug) {
                    print(cmd)
                    print(args)
                }
                rc <- system2(cmd, args=args, env=env, stdout=logfile, stderr=logfile)
                if (debug) print(rc)
            }
        }
        endtime <- Sys.time()

        if (rc == 0) {
            good <- good + 1
            cat(green("success"))
            ack(msg)
        } else if (rc == 2) {
            skipped <- skipped + 1
            cat(blue("skipped"))
            ack(msg)
        } else {
            bad <- bad + 1
            cat(red("failure"))
            ack(msg)
        }
        cat("", "at", format(endtime),
            paste0("(",green(good), "/", blue(skipped), "/", red(bad), ")"),
            "\n")

        row <- data.frame(package=tok[1],
                          version=tok[2],
                          result=rc,
                          starttime=format(starttime),
                          endtime=format(endtime),
                          runtime=as.numeric(difftime(endtime, starttime, units="secs")),
                          runner=pid,
                          host=hostname)
        if (debug) print(row)
        insertRowLocked(db, row)
    }
    requeue_failed_messages(q) # there is no default 'pickup' of requeues messages though
    lst <- list_messages(q)
    lst
}

##' @rdname dequeueJobs
dequeueDepends <- function(package, directory) {
    db <- getQueueFile(package=package, path=directory)
    q <- ensure_queue("depends", db = db)

    if (!is.null(cfg <- getConfig())) {
        if ("setup" %in% names(cfg) && nzchar(cfg$setup)) source(cfg$setup)
        if ("libdir" %in% names(cfg)) {
            fullLibDir <- normalizePath(cfg$libdir, mustWork = FALSE)
            .libPaths(fullLibDir)
            Sys.setenv("R_LIBS_USER"=fullLibDir)
            if (!dir.exists(fullLibDir)) {
                dir.create(fullLibDir, recursive = TRUE, showWarnings = FALSE)
            }
        }
    }


    ## work down messages, if any
    while (!is.null(msg <- try_consume(q))) {
        pkg <- msg$message
        try(install.packages(pkg)) # rc is useless
        ack(msg)
    }
    requeue_failed_messages(q)
    lst <- list_messages(q)
    lst
}


globalVariables(c(".pkgenv")) # pacify R CMD check
