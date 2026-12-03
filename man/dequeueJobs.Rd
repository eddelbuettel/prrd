% tinyrox says don't edit this manually, but it can't stop you!
\name{dequeueJobs}
\alias{dequeueJobs}
\alias{dequeueDepends}
\title{Dequeue and run reverse-dependency checks, possibly in parallel}
\usage{
dequeueJobs(
  package,
  directory,
  exclude = NULL,
  date = format(Sys.Date()),
  skipexclude = FALSE
)

dequeueDepends(package, directory)
}
\arguments{
\item{package}{A character variable denoting a package}

\item{directory}{A character variable denoting a directory for the queuefile}

\item{exclude}{An optional character variable denoting an exclusion set csv file}

\item{date}{Optional character variable describing a date (as part of the queue
file, default is current date.}

\item{skipexclude}{A boolean switch whether to skip exclusion list, default is
\sQuote{FALSE}}
}
\value{
A queue is create as a side effect, its elements are returned invisibly
in verbose mode only.
}
\description{
This function consumes previously enqueued jobs for reverse dependency checks.
It is set up in such a way that multiple distinct and independent process can
run checks in parallel without effecting each other. If the underlying queue
file is on a network drive, this should may also work across multiple machines.
}
