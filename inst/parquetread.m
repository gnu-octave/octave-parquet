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
## @deftypefn {} {@var{retval} =} parquetread (@var{filename})
## @deftypefnx {} {@var{retval} =} parquetread (@var{filename}, @var{propertyname}, @var{propertyvalue} @dots{})
## Retrieve information about a parquet file.
##
## @subsubheading Inputs
## @var{filename} - filename to read
##
## @var{propertyname}, @var{propertyvalue} - property name/value pairs.
##
## Each property name is expected to be a string, where valid values are:
##
## @table @asis
## @item OutputType
## String type that the data will be returned as.@*
## 'auto' - 
## @end table
##
## @subsubheading Outputs
## @var{retval} - struct containing information about the file.
##
## @seealso{parquetinfo}
## @end deftypefn

function retval = parquetread (filename, varargin)
  # is file a url ?
  if nargin < 1 || !ischar(filename)
    error ("Expected inpput of filename");
  endif

  outputtype = "auto";
  readargs = {};
 
  if nargin > 1
    if mod (numel(varargin), 2) != 0
      error ("expected property name, value pairs");
    endif
    if !iscellstr (varargin (1:2:nargin-1))
      error ("expected property names to be strings");
    endif

    for idx=1:2:numel(varargin)-1
      n = varargin{idx};
      v = varargin{idx+1};

      # mostly just checking these are here
      if strcmp(n, "OutputType")
        if !ischar(v)
          error ("expected OutputType as 'auto', 'struct', 'table' or 'timetable'");
        endif
        # TODO: allowed types
        outputtype = v;
      elseif strcmp(n, "SelectedVariableNames")
        if !iscellstr(v) && !ischar(v)
          error ("expected SelectedVariablieNames to be string or cellstr");
        endif
      elseif strcmp(n, "RowTimes")
        # currently ignoring
      elseif strcmp(n, "StartTime")
        # currently ignoring
      elseif strcmp(n, "SampleRate")
        # currently ignoring
      elseif strcmp(n, "TimeStep")
        # currently ignoring
      elseif strcmp(n, "RowStep")
        # currently ignoring
      elseif strcmp(n, "RowFilter")
        if ! isa(v, "rowfilter")
          error ("Expected RowFilter as a rowfilter object");
        endif
        v = expressionTree(v);
      elseif strcmp(n, "VariableNamingRule")
        # currently ignoring
      elseif strcmp(n, "RowGroups")
        if !isnumeric(v)
          error ("Expected RowGroups as number scalar or vector.");
        endif
      else
        error ("Unknown property '%s'", n);
      endif

      readargs{end+1} = n;
      readargs{end+1} = v;
    endfor
  endif

  retval = __parquetread__ (filename, readargs{:});

  if strcmp(outputtype, "auto")
    if exist ("struct2table") != 0
      retval = struct2table(retval);
    endif
  elseif strcmp(outputtype, "table")
    retval = struct2table(retval);
  endif
endfunction

%!test
%! n = file_in_loadpath("data/outages.parquet");
%! s = parquetread(n);
%! if isa(s, "table")
%!  fields = char(s.Properties.VariableNames);
%! else
%!   fields = char(fieldnames(s));
%! endif
%! assert(fields, char({'Region';'OutageTime';'Loss';'Customers';,'RestorationTime';'Cause'}));
%! assert(numel(s.Region), 16);

%!test
%! n = file_in_loadpath("data/outages.parquet");
%! s = parquetread(n, "SelectedVariableNames", {"Region","Customers"});
%! if isa(s, "table")
%!  fields = char(s.Properties.VariableNames);
%! else
%!   fields = char(fieldnames(s));
%! endif
%! assert(fields, char({'Region';'Customers'}));
%! assert(numel(s.Region), 16);

%!test
%! n = file_in_loadpath("data/outages.parquet");
%! s = parquetread(n, "RowGroups", 1);
%! assert(numel(s.Region), 16);

%!test
%! n = file_in_loadpath("data/outages.parquet");
%! s = parquetread(n, "OutputType", "auto");
%! assert(numel(s.Region), 16);
%! s = parquetread(n, "OutputType", "struct");
%! assert(isstruct(s));

%!xtest
%! # expected fail if no datatypes
%! n = file_in_loadpath("data/outages.parquet");
%! s = parquetread(n, "OutputType", "table");
%! assert(isa(s, "table"));

