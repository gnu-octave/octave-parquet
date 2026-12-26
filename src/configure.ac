#                                               -*- Autoconf -*-
# Process this file with autoconf to produce a configure script.
#
### Copyright (C) 2022-2026 John Donoghue <john.donoghue@ieee.org>
###
### This program is free software; you can redistribute it and/or
### modify it under the terms of the GNU General Public License as
### published by the Free Software Foundation; either version 3 of the
### License, or (at your option) any later version.
###
### This program is distributed in the hope that it will be useful,
### but WITHOUT ANY WARRANTY; without even the implied warranty of
### MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU
### General Public License for more details.
###
### You should have received a copy of the GNU General Public License
### along with this program; if not, see
### <http://www.gnu.org/licenses/>.

AC_PREREQ([2.67])
AC_INIT([Octave Parquet], [0.0.3])
AC_CONFIG_HEADERS([config.h])
AC_CONFIG_MACRO_DIRS([m4])
AH_TOP([#include "undef-ah-octave.h"])

AC_PROG_SED
AC_PROG_GREP

AC_CHECK_TOOL([MKOCTFILE], [mkoctfile], [none])
if [ test "x$MKOCTFILE" = "xnone" ]; then
  AC_MSG_ERROR([*** 'mkoctfile' not found.])
fi
AC_CHECK_TOOL([OCTAVE_CONFIG], [octave-config] ,[])
test -z "$OCTAVE_CONFIG" && OCTAVE_CONFIG=$MKOCTFILE

# try get around possible spaces in the path
if test "X${IGNORE_MINGW_PATH_MODIFICATION}" == "X"; then
  MSYSTEM="${MSYSTEM}"
else
  MSYSTEM="none"
fi

if test "X${IGNORE_MINGW_PATH_MODIFICATION}" == "X"; then
case X$MSYSTEM in
  XMINGW*)
    # try demangle spaces in escaped input strings
    MKOCTFILE=`echo $MKOCTFILE | $SED "s,\\\\\ ,?,g"`
    OCTAVE_CONFIG=`echo $OCTAVE_CONFIG | $SED "s,\\\\\ ,?,g"`
    ;;
  *)
    ;;
esac
fi

CXX=`${MKOCTFILE} -p CXX`

# The check for flags to enable C++11 is broken with a C++20 compiler (because
# the type of u8"" literals changed) in autoconf before version 2.73.
# Octave requires C++11 since version 4.2, so it is enabled by the CXX as
# returned by mkoctfile. Skip broken check which would demote to C++11.
ac_cv_prog_cxx_cxx11=""

save_CXX="$CXX"
AC_PROG_CXX
AC_PROG_CXXCPP

AC_LANG(C++)

# check can access std c files
AC_CHECK_HEADERS([string.h])

## octave API tests
save_CXX="$CXX"
save_CXXFLAGS="$CXXFLAGS"
save_LIBS="$LIBS"
save_LDFLAGS="$LDFLAGS"

CXX=`${MKOCTFILE} -p CXX`
OCTINCLUDEDIR="${OCTINCLUDEDIR:-`$MKOCTFILE -p OCTINCLUDEDIR`}/.."
OCTLIBDIR=${OCTLIBDIR:-`$MKOCTFILE -p OCTLIBDIR`}

case X$MSYSTEM in
  XMINGW64*)
    OCTAVE_HOME=`${MKOCTFILE} -p OCTAVE_HOME | $SED 's,\\\\,/,g'`
    # change \ to / and replace octave home part with mingw part
    OCTINCLUDEDIR=`echo $OCTINCLUDEDIR | $SED -e 's,\\\\,/,g' -e "s,${OCTAVE_HOME},/mingw64,g"`
    OCTLIBDIR=`echo $OCTLIBDIR | $SED -e 's,\\\\,/,g' -e "s,${OCTAVE_HOME},/mingw64,g"`
    ;;
  XMINGW32*)
    OCTAVE_HOME=`${MKOCTFILE} -p OCTAVE_HOME | $SED 's,\\\\,/,g'`
    # change \ to / and replace octave home part with mingw part
    OCTINCLUDEDIR=`echo $OCTINCLUDEDIR | $SED -e 's,\\\\,/,g' -e "s,${OCTAVE_HOME},/mingw32,g"`
    OCTLIBDIR=`echo $OCTLIBDIR | $SED -e 's,\\\\,/,g -e "s,${OCTAVE_HOME},/mingw32,g"'`
    ;;
  *)
    ;;
esac

CXXFLAGS="-I$OCTINCLUDEDIR $CXXFLAGS"
LDFLAGS="-L$OCTLIBDIR $LDFLAGS"
LIBS="-loctinterp $LIBS"

# includes
AC_CHECK_HEADERS([octave/interpreter.h octave/oct-time.h],
  [],
  [],
  [#include <octave/oct.h>]
)

dnl since we Octave 6+, there are not many types that have changed
OF_OCTAVE_LIST_ALT_SYMS([

[dnl
  [octave_time],
  [octave::sys::time],
  [[octave::sys::time t;]],
  [OCTAVE__TIME],
  [[#include <octave/oct-time.h>]],
  [[#include <octave/oct-time.h>]]
],

[dnl
  [file_stat],
  [octave::sys::file_stat],
  [[octave::sys::file_stat();]],
  [OCTAVE__FILE_STAT],
  [#include <octave/file-stat.h>],
  [#include <octave/file-stat.h>]
]

],[oct-alt-includes.h])

CC=$save_CXX
CXXFLAGS=$save_CXXFLAGS
LIBS="$save_LIBS"
LDFLAGS="$save_LDFLAGS"

# Check for Windows
AC_MSG_CHECKING([for windows])
have_windows=no
AC_COMPILE_IFELSE([AC_LANG_PROGRAM([[
   #include <windows.h>
   #ifndef __WIN32__
     #error "Not windows!"
   #endif
  ]], [])],
 [AC_MSG_RESULT([yes])
  have_windows=yes],
 [AC_MSG_RESULT([no])])

PKG_PROG_PKG_CONFIG

# Check for Parquet (e.g., minimum version 1.0.0)
PKG_CHECK_MODULES([PARQUET], [parquet >= 17.0.0], [
    AC_DEFINE([HAVE_PARQUET], [1], [Define if Apache Parquet is available])
    have_parquet=yes
], [
    have_parquet=no
    AC_MSG_WARN([Apache Parquet not found via pkg-config])
])
if test $have_parquet = no; then
 AC_MSG_ERROR([*** Could not find parquet - development headers not installed?])
fi

PKG_CHECK_MODULES([ARROW], [arrow >= 17.0.0], [
    AC_DEFINE([HAVE_ARROW], [1], [Define if Apache Arrow is available])
    have_arrow=yes
], [
    have_arrow=no
    AC_MSG_WARN([Apache Arrow not found via pkg-config])
])
if test $have_arrow = no; then
 AC_MSG_ERROR([*** Could not find parquet - development headers not installed?])
else
  AC_MSG_CHECKING([Apache Arrow version])
  ARROW_VERSION=`$PKG_CONFIG --modversion arrow`
  AC_MSG_RESULT([$ARROW_VERSION])

  AC_MSG_CHECKING([C++ standard required by Apache Arrow])
  # Check whether C++20 is required by Apache Arrow
  AS_IF([test -n "$ARROW_VERSION"], [
    arrow_major_version=`echo "$ARROW_VERSION" | sed 's/\..*//'`

  AS_IF([test "$arrow_major_version" -ge 23], [
    ARROW_CXXFLAGS="-std=c++20"
    ], [
    ARROW_CXXFLAGS=""
    ])
  ])
  AS_IF([test -n "$ARROW_CXXFLAGS"], [
  AC_MSG_RESULT([C++20])
  ], [
    AC_MSG_RESULT([default])
  ])

  AC_SUBST([ARROW_CXXFLAGS])
fi

PKG_CHECK_MODULES([ARROW_COMPUTE], [arrow-compute >= 17.0.0], [
    AC_DEFINE([HAVE_ARROW_COMPUTE], [1], [Define if Apache Arrow Compute is available])
    have_arrow_compute=yes
], [
    have_arrow_compute=no
    AC_MSG_WARN([Apache arrow-compute not found via pkg-config])
])
if test $have_arrow_compute = no; then
 AC_MSG_ERROR([*** Could not find arrow-compute - development headers not installed?])
fi


AC_CONFIG_FILES([Makefile])
AC_OUTPUT
