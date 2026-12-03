% tinyrox says don't edit this manually, but it can't stop you!
\name{enqueueJobs}
\alias{enqueueJobs}
\alias{enqueueDepends}
\title{Enqueues reverse-dependent packages}
\usage{
enqueueJobs(package, directory, dbfile = "", addfailed = FALSE)

enqueueDepends(package, directory)
}
\arguments{
\item{package}{A character variable denoting a package}

\item{directory}{A character variable denoting a directory}

\item{dbfile}{Optional character with path to previous runs db file}

\item{addfailed}{Optional logical swith to add previous failures}
}
\value{
A queue is create as a side effect, its elements are returned invisibly
}
\description{
This function relies on the \code{\link{available.packages}} function from R
along with the \code{liteq} package. The \code{getQueueFile} function is used to
determine the queue file directory and name.
}
\examples{
\dontrun{
td <- tempdir()
options(repos=c(CRAN="https://cloud.r-project.org"))
jobsdf <- enqueueJobs(package="digest", directory=td)
}
}
