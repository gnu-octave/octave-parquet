Octave Parquet
--------------

Basic Octave Parquet file read/write functionality using the
[Apache Parquet libraries](https://parquet.apache.org/)

It provides the following functions:

 * parquetread
 * parquetwrite
 * parquetinfo

## Requirements

To compile the package, parquet-libs-devel needs to be installed.

To use rowfilters, and tables, the octave datatypes package must be installed.

### Install and loading

The toolkit can be installed using the command:

    pkg install parquet

After installation, load the package in order to use it.

    pkg load parquet

**Note:** The package needs to loaded each time Octave is run in order to use the package.

If the datatypes package is available, it will be loaded to provide rowfilter
and table functionality.

### Running tests

The test suite can be run in octave using the command:

    pkg test parquet

# Documentation

On newer versions of Octave, on loading the package the documentation will be available in the
Octave documentation pages.

The Documentation is also installed as a PDF in the installed package folder.

Online documentation is also available at
https://gnu-octave.github.io/octave-parquet/

## Reporting Bugs

Bugs can be filed on the [issue tracker](https://github.com/gnu-octave/octave-parquet/issues).
