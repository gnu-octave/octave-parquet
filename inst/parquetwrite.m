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
## @deftypefn {} {} parquetwrite (@var{filename}, @var{data})
## @deftypefnx {} {} parquetwrite (@var{filename}, @var{data}, @var{propertyname}, @var{propertyvalue} @dots{})
## Write data to a parquet file.
##
## @subsubheading Inputs
## @var{filename} - filename to write
##
## @var{data} - data to write to file (either a table or a structure)
##
## @var{propertyname}, @var{propertyvalue} - property name/value pairs.
##
## Currently the most properties are ignored, with the exceptions of:
## @table @asis
## @item Version
## Set the version using either "1.0" or "2.0"
## @item RowGroupHeights
## Scalar or vector for height of each row group. The sum of the row groups must match the
## number of rows in the data. 
## @item VariableNames
## String array of variable names to use instead of the table/struct column names. If specified,
## it must have the same number of values as the columns in the data.
## @item VariableCompression
## String or string array of compression to use. If it is a string, it will be applied to all columns.
## If it is an array of strings, there must be a compression string specified for each column.@*
## Known compression types are:
## 'snappy' (default), 'brotli', 'zstd', 'gzip' and 'uncompressed'
## @item VariableEncoding
## String or string array of encoding to use. If it is a string, it will be applied to all columns.
## If it is an array of strings, there must be an encoding string specified for each column.@*
## Known encoding types are:
## 'auto' (default), 'dictionary' and 'plain'
## @end table
##
## @subsubheading Outputs
## N/A
##
## @subsubheading Examples
## Write a structure to a file
## @example
## @code {
##   data = struct("Id", @{[1,2,3]@}, "Name", @{@{'Name A','Name2','Name 3'@}@});
##   parquetwrite("test.parquet", data);
## }
## @end example
##
## Write a table to a file
## @example
## @code {
##  Id = @{1;2;3@};
##  Name = @{'Name A';'Name2';'Name 3'@};
##  data = table(Id, Name);
##  parquetwrite("test.parquet", data);
## }
## @end example
##
## Write a structure to a version 1 file
## @example
## @code {
##   data = struct("Id", @{[1,2,3]@}, "Name", @{@{'Name A','Name2','Name 3'@}@});
##   parquetwrite("test.parquet", data, "version", "1.0");
## }
## @end example
##
## @seealso{parquetread, parquetinfo}
## @end deftypefn

function retval = parquetwrite (filename, data, varargin)
  if nargin < 1 || !ischar(filename)
    error ("Expected input of filename");
  endif
  if nargin < 2
    error ("Expected input of table or struct data");
  endif

  # if table, convert
  if isa(data, "table")
    data = table2struct(data, 'ToScalar', true);
  elseif iscell(data)
    data = cell2struct(data);
  elseif !isstruct(data)
    error ("Expected input of table or struct data");
  endif
 
  if nargin > 2
    if mod (numel(varargin), 2) != 0
      error ("Expected property name, value pairs");
    endif
    if !iscellstr (varargin (1:2:numel(varargin)))
      error ("Expected property names to be strings");
    endif

    for idx=1:2:numel(varargin)-1
      n = varargin{idx};
      v = varargin{idx+1};

      if strcmp(n, "Version")
        if ! (ischar(v) && any(strcmp (v, {"1.0", "2.0"})))
          error ("Expected Version input as either '1.0' or '2.0'")
        endif
      elseif strcmp(n, "RowGroupHeights")
        if ! (isnumeric(v) && (isscalar(v) || isvector(v)) && all(v >= 0))
          error ("Expected RowGroupHeights as positive scalar or vector")
        endif
      elseif strcmp(n, "VariableEncoding")
        if ! ischar(v) && !iscellstr(v)
          error ("Expected VariableEncoding as string or cellstr")
        endif
        known_encoding = {'auto', 'dictionary', 'plain'};
        c = fieldnames(data);
        if ischar(v)
          # one encoding - used for all
          if ! strcmp (v, known_encoding)
            error ("Expected VariableEncoding values to be 'auto', 'dictionary' or 'plain'");
          endif
        else
          if numel(c) != numel(v)
            error ("Expected number of VariableEncoding values to match columns in data");
          endif
          if ! (all(cellfun(@(s) any(strcmp(s, known_encoding)), v(:))))
            error ("Expected VariableEncoding values to be 'auto', 'dictionary' or 'plain'");
          endif
        endif
      elseif strcmp(n, "VariableCompression")
        if ! ischar(v) && !iscellstr(v)
          error ("Expected VariableCompression as string or cellstr")
        endif
        known_compression = {'snappy' 'brotli' 'zstd' 'gzip' 'uncompressed'};
        c = fieldnames(data);
        if ischar(v)
          # one compression - used for all
          if ! strcmp (v, known_compression)
            error ("Expected VariableCompression values to be 'snappy', 'brotli', 'zstd', 'gzip' or 'uncompressed'");
          endif
        else
          if numel(c) != numel(v)
            error ("Expected number of VariableCompression values to match columns in data");
          endif
          if ! (all(cellfun(@(s) any(strcmp(s, known_compression)), v(:))))
            error ("Expected VariableCompression values to be 'snappy', 'brotli', 'zstd', 'gzip' or 'uncompressed'");
          endif
        endif
      elseif strcmp(n, "VariableNames")
        if ! ischar(v) && !iscellstr(v)
          error ("Expected VariableNames as string or cellstr")
        endif
        c = fieldnames(data);
        if ischar(v)
          if numel(c) != 1
            error ("Expected number of VariableNames values to match columns in data");
          endif
        else
          if numel(c) != numel(v)
            error ("Expected number of VariableNames values to match columns in data");
          endif
        endif
      endif
    endfor
  endif
  __parquetwrite__ (filename, data, varargin{:});
endfunction

%!error <Expected input of filename> parquetwrite() 
%!error <Expected input of table or struct data> parquetwrite("test") 
%!error <Expected input of table or struct data> parquetwrite("test", "")
%!error <Expected input of filename> parquetwrite(1, struct("A", {{1}}, "B", {{"Test"}}))
%!error <Expected property name, value pairs> parquetwrite("test", struct("A", {{1}}, "B", {{"Test"}}), "Property")
%!error <Expected property names to be strings> parquetwrite("test", struct("A", {{1}}, "B", {{"Test"}}), 1, "1.0")
%!error <Expected Version input as either '1.0' or '2.0'> parquetwrite("test", struct("A", {{1}}, "B", {{"Test"}}), "Version", "3.0")
%!error <Expected VariableNames as string or cellstr> parquetwrite("test", struct("A", {{1}}, "B", {{"Test"}}), "VariableNames", 1)
%!error <Expected number of VariableNames values to match columns in data> parquetwrite("test", struct("A", {{1}}, "B", {{"Test"}}), "VariableNames", {"A"})
%!error <Expected VariableCompression as string or cellstr> parquetwrite("test", struct("A", {{1}}, "B", {{"Test"}}), "VariableCompression", 1)
%!error <Expected VariableCompression values to be 'snappy',> parquetwrite("test", struct("A", {{1}, "B", {{"Test"}}}), "VariableCompression", "unknown")
%!error <Expected number of VariableCompression values to match columns in data> parquetwrite("test", struct("A", {{1}}, "B", {{"Test"}}), "VariableCompression", {"uncompressed"})

%!test
%! n = tempname();
%! s = struct("Id", {[1;2;3]}, "Name", {{'Name A';'Name2';'Name 3'}});
%! parquetwrite(n, s);
%! s = parquetinfo(n);
%! fn = sort(fieldnames(s));
%! en = sort({'FileName'; 'FileSize'; 'NumRowGroups'; 'RowGroupHeights'; 'VariableNames'; 'VariableTypes'; 'VariableCompression'; 'VariableEncoding'; 'Version'});
%! assert(fn, en);
%! assert(s.NumRowGroups, 1);
%! assert(s.Version, "2.0");
%! assert(numel(s.VariableNames), 2);
%! x = parquetread(n, 'OutputType', 'struct');
%! assert(isstruct(x));
%! assert(fieldnames(x), {'Id';'Name'});
%! assert(rows(x), 3);
%! delete(n);

%!test
%! n = tempname();
%! s = struct("Id", {[1;2;3]}, "Name", {{'Name A';'Name2';'Name 3'}});
%! parquetwrite(n, s, "Version", "1.0");
%! s = parquetinfo(n);
%! fn = sort(fieldnames(s));
%! en = sort({'FileName'; 'FileSize'; 'NumRowGroups'; 'RowGroupHeights'; 'VariableNames'; 'VariableTypes'; 'VariableCompression'; 'VariableEncoding'; 'Version'});
%! assert(fn, en);
%! assert(s.NumRowGroups, 1);
%! assert(s.Version, "1.0");
%!
%! s = struct("Id", {[1;2;3]}, "Name", {{'Name A';'Name2';'Name 3'}});
%! parquetwrite(n, s, "Version", "2.0");
%! s = parquetinfo(n);
%! fn = sort(fieldnames(s));
%! en = sort({'FileName'; 'FileSize'; 'NumRowGroups'; 'RowGroupHeights'; 'VariableNames'; 'VariableTypes'; 'VariableCompression'; 'VariableEncoding'; 'Version'});
%! assert(fn, en);
%! assert(s.NumRowGroups, 1);
%! assert(s.Version, "2.0");
%! delete(n);

%!testif ; exist("struct2table") <Needs datatypes package>
%! n = tempname();
%! s = struct("Id", {[1;2;3]}, "Name", {{'Name A';'Name2';'Name 3'}});
%! s = struct2table(s);
%! parquetwrite(n, s);
%! s = parquetinfo(n);
%! fn = sort(fieldnames(s));
%! en = sort({'FileName'; 'FileSize'; 'NumRowGroups'; 'RowGroupHeights'; 'VariableNames'; 'VariableTypes'; 'VariableCompression'; 'VariableEncoding'; 'Version'});
%! assert(fn, en);
%! assert(s.NumRowGroups, 1);
%! assert(s.Version, "2.0");
%! assert(numel(s.VariableNames), 2);
%! x = parquetread(n, 'OutputType', 'struct');
%! assert(isstruct(x));
%! assert(fieldnames(x), {'Id';'Name'});
%! assert(rows(x), 3);
%! delete(n);

%!test
%! n = tempname();
%! s = struct("Id", {[1;2;3;4;5;6;7;8;9;10]}, "Name", {{'Name1';'Name2';'Name3';'Name4';'Name5';'Name6';'Name7';'Name8';'Name9';'Name10'}});
%! parquetwrite(n, s);
%! info = parquetinfo(n);
%! assert(info.NumRowGroups, 1);
%! assert(info.RowGroupHeights, 10);
%!
%! parquetwrite(n, s, "RowGroupHeights", 10);
%! info = parquetinfo(n);
%! assert(info.NumRowGroups, 1);
%! assert(info.RowGroupHeights, 10);
%!
%! parquetwrite(n, s, "RowGroupHeights", [5 2 0 1 2]);
%! info = parquetinfo(n);
%! assert(info.NumRowGroups, 5);
%! assert(info.RowGroupHeights, [5; 2; 0; 1; 2]);
%!
%! delete(n);

%!test
%! n = tempname();
%! s = struct("Id", {[1;2;3]}, "Name", {{'Name A';'Name2';'Name 3'}});
%! parquetwrite(n, s, "VariableNames", {'Id1' 'Name1'});
%! x = parquetread(n, 'OutputType', 'struct');
%! assert(isstruct(x));
%! assert(fieldnames(x), {'Id1';'Name1'});
%! delete(n);

%!test
%! n = tempname();
%! s = struct("Id", {[1;2;3]}, "Name", {{'Name A';'Name2';'Name 3'}});
%! # Default
%! parquetwrite(n, s);
%! x = parquetinfo(n);
%! assert(x.VariableCompression{1}, "snappy");
%! assert(x.VariableCompression{2}, "snappy");
%!
%! parquetwrite(n, s, 'VariableCompression', "uncompressed");
%! x = parquetinfo(n);
%! assert(x.VariableCompression{1}, "uncompressed");
%! assert(x.VariableCompression{2}, "uncompressed");
%!
%! parquetwrite(n, s, 'VariableCompression', {"uncompressed", "snappy"});
%! x = parquetinfo(n);
%! assert(x.VariableCompression{1}, "uncompressed");
%! assert(x.VariableCompression{2}, "snappy");
%! delete(n);

%!test
%! n = tempname();
%! s = struct("Id", {[1;2;3]}, "Name", {{'Name A';'Name2';'Name 3'}});
%! # Default
%! parquetwrite(n, s, 'VariableEncoding', "auto");
%! x = parquetinfo(n);
%! assert(x.VariableEncoding{1}, "dictionary");
%!
%! parquetwrite(n, s, 'VariableEncoding', "auto");
%! x = parquetinfo(n);
%! assert(x.VariableEncoding{1}, "dictionary");
%! assert(x.VariableEncoding{2}, "dictionary");
%!
%! parquetwrite(n, s, 'VariableEncoding', "plain");
%! x = parquetinfo(n);
%! assert(x.VariableEncoding{1}, "plain");
%! assert(x.VariableEncoding{2}, "plain");
%!
%! parquetwrite(n, s, 'VariableEncoding', {"dictionary", "plain"});
%! x = parquetinfo(n);
%! assert(x.VariableEncoding{1}, "dictionary");
%! assert(x.VariableEncoding{2}, "plain");
%! delete(n);
