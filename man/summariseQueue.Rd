% tinyrox says don't edit this manually, but it can't stop you!
\name{summariseQueue}
\alias{summariseQueue}
\title{Summarise results from (potentially parallel) reverse-dependency check}
\usage{
summariseQueue(
  package,
  directory,
  dbfile = "",
  extended = FALSE,
  foghorn = FALSE
)
}
\arguments{
\item{package}{A character variable denoting a package}

\item{directory}{A character variable denoting a directory}

\item{dbfile}{A character variable for an optional override which, if
present, is used over \sQuote{package} and \sQuote{directory}.}

\item{extended}{A boolean variable to select extended analysis of
failures, default is \code{FALSE} which skips this.}

\item{foghorn}{A boolean variable to invoke the \CRANpkg{foghorn} to
retrieve and review CRAN result status, default is \code{FALSE} which
skips this.}
}
\value{
NULL, invisibly
}
\description{
Summarises results from a reverse-dependency check
}
