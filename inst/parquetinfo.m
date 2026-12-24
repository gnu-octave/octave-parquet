## Copyright (C) 2026 John Donoghue <john.donoghue@ieee.org>
## 
## This program is free software: you can redistribute it and/or modify it
## under the terms of the GNU General Public License as published by
## the Free Software Foundation, either version 3 of the License, or
## (at your option) any later version.
## 
## This program is distributed in the hope that it will be useful, but
## WITHOUT ANY WARRANTY; without even the implied warranty of
## MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
## GNU General Public License for more details.
## 
## You should have received a copy of the GNU General Public License
## along with this program.  If not, see
## <https://www.gnu.org/licenses/>.

## -*- texinfo -*- 
## @deftypefn {} {@var{retval} =} parquetinfo (@var{filename})
## Retrieve information about a parquet file.
##
## @subsubheading Inputs
## @var{filename} - filename to read
##
## @subsubheading Outputs
## @var{retval} - ParquetInfo object containing information about the file.
##
## The object contains the following field names:
## @table @asis
## @item FileName
## Filename of the file
## @item FileSize
## Size of the file
## @item NumRowGroups
## Number of row groups in the file.
## @item RowGroupHeights
## Number of rows in each row group
## @item VariableNames
## string array of the variable names
## @item VariableTypes
## string array of the variable types
## @item VariableCompression
## string array of the variable compression
## @item VariableEncoding
## string array of the variable encoding
## @item Version
## String of parquet file version (1.0 or 2.0)
## @end table
##
##
## @subsubheading Examples:
## @example
## # Read the mertadata of a parquet file
## @code {
## info = parquetinfo('somefile.parquet');
## }
## @kbd {
## info =
##   parquet.ParquetInfo with properties:
## 
##     FileName = somefile.parquet
##     FileSize = 542
##     NumRowGroups = 1
##     RowGroupHeights = 3
##     VariableNames =
##     @{
##       [1,1] = Id
##       [2,1] = Name
##     @}
## 
##     VariableTypes =
##     @{
##       [1,1] = double
##       [2,1] = string
##     @}
## 
##     VariableCompression =
##     @{
##       [1,1] = uncompressed
##       [2,1] = uncompressed
##     @}
## 
##     VariableEncoding =
##     @{
##       [1,1] = dictionary
##       [2,1] = dictionary
##     @}
## 
##     Version = 2.0
## }
## @end example
##
## @seealso{parquetread}
## @end deftypefn

function retval = parquetinfo (filename)
  if nargin < 1 || !ischar(filename)
    error ("Expected input of filename");
  endif
  retval = parquet.ParquetInfo(__parquetinfo__ (filename));
endfunction

%!error <Expected input of filename> parquetinfo();
%!error <Expected input of filename> parquetinfo(1);
# expects that tempname doesnt somehow exist
%!error <Failed to open local file> parquetinfo(tempname);

%!test
%! n = file_in_loadpath("data/outages.parquet");
%! s = parquetinfo(n);
%! fn = sort(fieldnames(s));
%! en = sort({'FileName'; 'FileSize'; 'NumRowGroups'; 'RowGroupHeights'; 'VariableNames'; 'VariableTypes'; 'VariableCompression'; 'VariableEncoding'; 'Version'});
%! assert(fn, en);
%! assert(s.NumRowGroups, 1);
%! assert(s.Version, "2.0");
%! assert(numel(s.VariableNames), 6);
%! assert(s.FileSize, 4293);
