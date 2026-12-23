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
## @deftypefn {} {@var{retval} =} ParquetInfo ()
## ParquetInfo class for information about a parquet file.
##
## @subsubheading Properties
## The object contains the following property names:
## @table @asis
## @item FileName
## Filename of the file
## @item FileSize
## Size of the file
## @item NumRowGroups
## Number of row groups in the file.
## @item RowGroupHeights
## Number of rows in each rowgroup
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
## @seealso{parquetinfo}
## @end deftypefn

classdef ParquetInfo
  properties (SetAccess=private)
    FileName;
    FileSize;
    NumRowGroups;
    RowGroupHeights;
    VariableNames;
    VariableTypes;
    VariableCompression;
    VariableEncoding;
    Version;
  endproperties

  methods
    function obj = ParquetInfo(s)
      if nargin == 0
        return;
      endif
      obj.FileName = s.FileName;
      obj.FileSize = s.FileSize;
      obj.NumRowGroups = s.NumRowGroups;
      obj.RowGroupHeights = s.RowGroupHeights;
      obj.VariableNames = s.VariableNames;
      obj.VariableTypes = s.VariableTypes;
      obj.VariableCompression = s.VariableCompression;
      obj.VariableEncoding = s.VariableEncoding;
      obj.Version = s.Version;
    endfunction
  endmethods

  methods (Hidden)
    function rf = rowfilter (s)
      if ! exist("rowfilter")
        error ("No rowfilter functionality is available");
      endif
      rf = rowfilter(s.VariableNames);
    endfunction
  endmethods
endclassdef

%!test
%! # build struct
%! s = {};
%! s.FileName = "test";
%! s.FileSize = 100;
%! s.NumRowGroups = 1;
%! s.RowGroupHeights = 2;
%! s.VariableNames = {'A'; 'B'};
%! s.VariableTypes = {'string'; 'double'};
%! s.VariableCompression = {'snappy'; 'none'};
%! s.VariableEncoding = {'plain'; 'plain'};
%! s.Version  = "1.0";
%! c = parquet.ParquetInfo(s);
%! assert(isobject(c));
%! assert(class(c), "parquet.ParquetInfo");
%! assert(c.FileName, s.FileName);
%! assert(c.FileSize, s.FileSize);
%! assert(c.Version, s.Version);

