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
## Currently the input properties are ignored.
##
## @subsubheading Outputs
## N/A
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
  endif
 
  if nargin > 2
    if mod (numel(varargin), 2) != 0
      error ("expected property name, value pairs");
    endif
    if !iscellstr (varargin (1:2:nargin-1))
      error ("expected property names to be strings");
    endif

    for idx=1:2:numel(varargin)-1
      n = varargin{idx};
      v = varargin{idx+1};

      # TODO:

    endfor
  endif

   __parquetwrite__ (filename, data, varargin{:});
endfunction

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
%! delete n;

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
%! delete n;

