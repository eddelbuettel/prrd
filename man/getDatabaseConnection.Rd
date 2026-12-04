% tinyrox says don't edit this manually, but it can't stop you!
\name{getDatabaseConnection}
\alias{getDatabaseConnection}
\alias{dbWithWriteTransaction}
\alias{dbExecuteLocked}
\alias{dbGetQueryWrapped}
\alias{createTableLocked}
\alias{insertRowLocked}
\alias{createRunDataTableLocked}
\alias{dbWriteTableLocked}
\title{Database Helper Functions}
\usage{
getDatabaseConnection(file)

dbWithWriteTransaction(con, code, retry = TRUE)

dbExecuteLocked(file, code, ...)

dbGetQueryWrapped(file, code)

createTableLocked(file)

insertRowLocked(file, df)

createRunDataTableLocked(file)

dbWriteTableLocked(file, table, df, append = TRUE, overwrite = FAlSE)
}
\arguments{
\item{file}{A character variable pointing to a sqlite3 file}

\item{con}{A database connection object}

\item{code}{Exression to be executed}

\item{retry}{Boolean value, defaults to \sQuote{TRUE}}

\item{...}{Additional parameters, currently unused}

\item{df}{A one-row data.frame with results to be appended}

\item{table}{Character value with the database table to write to}

\item{append}{Boolean value whether to append to table or not, depends to \sQuote{TRUE}}

\item{overwrite}{Boolean value whether to overwrite table or not, depends to \sQuote{FALSE}}
}
\value{
A connection object
}
\description{
These functions return a connection, create a table and insert
a row of data, respectively.
}
