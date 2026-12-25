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
## Retrieve data from a parquet file.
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
## 'auto' - output as a table if table availability is available, otherwise as a structure array.@*
## 'table' - output as a table, or error if the functionality does not exist.@*
## 'structure' - output always as an array structure
## @item SelectedVariableNames
## An cell array of string values for the columns to retrieve. 
## @item StartTime
## Included for compatibility, but currently not implemented in parquetread
## @item SampleRate
## Included for compatibility, but currently not implemented in parquetread
## @item TimeStep
## Included for compatibility, but currently not implemented in parquetread
## @item RowTimes
## Included for compatibility, but currently not implemented in parquetread
## @item RowFilter
## A rowfilter for constraints on the data extraction. 
## @item VariableNamingRule
## Rule for variable naming:@*
##  "modify" — (default) Convert invalid variable names (as determined by the isvarname function) to valid column names.@*
##  "preserve" — Preserve variable names that are not valid identifiers such as variable names that include spaces and non-ASCII characters.
## @item RowGroups
## Numeric scalar or vector for the row groups to pull data from.
## @end table
##
## @subsubheading Outputs
## @var{retval} - struct/table containing the file data.
##
## @subsubheading Additional Notes
## Row filtering and table output are implemented using rowfilter
## and table from the datatypes package. It will be loaded if
## the package is available on load of the parquet package.
##
## @subsubheading Examples
## Read data from a file
## @example
## @code {
## data = parquetread("somefile.parquet")
## }
## @end example
##
## Read specific columns of data from a file that has columns for Id, Name and others.
## @example
## @code {
## data = parquetread("somefile.parquet", "SelectedVariableNames", @{'Id", 'Name'@})
## }
## @end example
##
## Read specific data from a file using a Rowfilter
## @example
## @code {
## # read info from file and create a row filter
## info = parquetinfo("somefile.parquet");
## rf = rowfilter(info);
## # read data from file where Id > 10
## data = parquetread("somefile.parquet", "RowFilter", rf.Id > 10)
## }
## @end example
##
## @seealso{parquetinfo}
## @end deftypefn

function retval = parquetread (filename, varargin)
  # is file a url ?
  if nargin < 1 || !ischar(filename)
    error ("Expected input of filename");
  endif

  outputtype = "auto";
  readargs = {};
  namerule = "modify";
 
  if nargin > 1
    if mod (numel(varargin), 2) != 0
      error ("Expected property name, value pairs");
    endif
    if !iscellstr (varargin (1:2:numel(varargin)))
      error ("Expected property names to be strings");
    endif

    for idx=1:2:numel(varargin)-1
      n = varargin{idx};
      v = varargin{idx+1};

      # mostly just checking these are here
      if strcmp(n, "OutputType")
        if !ischar(v)
          error ("Expected OutputType as 'auto', 'struct', 'table' or 'timetable'");
        endif
        # TODO: allowed types
        outputtype = v;
      elseif strcmp(n, "SelectedVariableNames")
        if !iscellstr(v) && !ischar(v)
          error ("Expected SelectedVariablieNames to be string or cellstr");
        endif
      elseif strcmp(n, "RowTimes")
        # currently ignoring
      elseif strcmp(n, "StartTime")
        # currently ignoring
      elseif strcmp(n, "SampleRate")
        # currently ignoring
      elseif strcmp(n, "TimeStep")
        # currently ignoring
      elseif strcmp(n, "RowFilter")
        if ! isa(v, "rowfilter")
          error ("Expected RowFilter as a rowfilter object");
        endif
        v = expressionTree(v);
      elseif strcmp(n, "VariableNamingRule")
        if ! (ischar(v) && any(strcmp (v, {"modify", "preserve"})))
          error ("Expected VariableNamingRule to be a string 'modify' or 'preserve'");
        endif
        namerule = v;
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

  if strcmp(namerule, "modify")
    # fix names
    retval = fix_struct_names(retval);
  endif

  if strcmp(outputtype, "auto")
    if exist ("struct2table") != 0
      retval = struct2table(retval);
    endif
  elseif strcmp(outputtype, "table")
    retval = struct2table(retval);
  endif
endfunction

function s = fix_struct_names(s)
  # fix struct names to be valid isvarname values
  fields = fieldnames (s);
  new_fields = fields;

  for i = 1:numel (fields)
    old_name = fields{i};

    if (! isvarname (old_name))
      new_name = matlab.lang.makeValidName (old_name);

      base_name = new_name;
      n = 1;

      while (any (strcmp (new_fields, new_name)))
        new_name = sprintf ("%s_%d", base_name, n);
        n++;
      endwhile

      s.(new_name) = s.(old_name);
      s = rmfield (s, old_name);

      new_fields{i} = new_name;
    endif
  endfor
endfunction

%!error <Expected input of filename> parquetread();
%!error <Expected input of filename> parquetread(1);
%!error <Expected property name, value pairs> parquetread("test", "Property");
%!error <Expected property names to be strings> parquetread("test", 1, "1.0");
%!error <Expected SelectedVariablieNames to be string or cellstr> parquetread("test", "SelectedVariableNames", []);
%!error <Expected VariableNamingRule to be a string> parquetread("test", "VariableNamingRule", "x");
# Expected tempname isnt an actual valid file
%!error <Error reading file> parquetread(tempname);

%!test
%! n = file_in_loadpath("data/outages.parquet");
%! s = parquetread(n);
%! if isa(s, "table")
%!  fields = char(s.Properties.VariableNames);
%! else
%!   fields = char(fieldnames(s));
%! endif
%! assert(fields, char({'Region';'OutageTime';'Loss';'Customers';,'RestorationTime';'Cause'}));
%! assert(rows(s), 16);

%!test
%! n = file_in_loadpath("data/outages.parquet");
%! s = parquetread(n, "SelectedVariableNames", {"Region","Customers"});
%! if isa(s, "table")
%!  fields = char(s.Properties.VariableNames);
%! else
%!   fields = char(fieldnames(s));
%! endif
%! assert(fields, char({'Region';'Customers'}));
%! assert(rows(s), 16);

%!test
%! n = file_in_loadpath("data/outages.parquet");
%! s = parquetread(n, "RowGroups", 1);
%! assert(rows(s), 16);

%!test
%! n = file_in_loadpath("data/outages.parquet");
%! s = parquetread(n, "OutputType", "auto");
%! assert(rows(s), 16);
%! s = parquetread(n, "OutputType", "struct");
%! assert(isstruct(s));

%!testif ; exist("struct2table") <Needs datatypes package>
%! n = file_in_loadpath("data/outages.parquet");
%! s = parquetread(n, "OutputType", "table");
%! assert(isa(s, "table"));

