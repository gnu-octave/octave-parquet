---
layout: "default"
permalink: "/functions/11_parquetread/"
pkg_name: "parquet"
pkg_version: "0.0.3"
pkg_description: "Basic Octave implementation for parquet read/write"
title: "Parquet Toolkit - parquetread"
category: "File I/O"
func_name: "parquetread"
navigation:
- id: "overview"
  name: "Overview"
  url: "/index"
- id: "Functions"
  name: "Function Reference"
  url: "/functions"
- id: "8_FileIO"
  name: "&nbsp;&nbsp;File I/O"
  url: "/functions/#8_FileIO"
  subitems:
- id: "news"
  name: "News"
  url: "/news"
- id: "manual"
  name: "Manual"
  url: "/manual"
---
{% raw %}<dl class="first-deftypefn def-block">
<dt class="deftypefn def-line" id="index-parquetread"><span><code class="def-type"><var class="var">retval</var> =</code> <strong class="def-name">parquetread</strong> <code class="def-code-arguments">(<var class="var">filename</var>)</code></span></dt>
<dt class="deftypefnx def-cmd-deftypefn def-line" id="index-parquetread-1"><span><code class="def-type"><var class="var">retval</var> =</code> <strong class="def-name">parquetread</strong> <code class="def-code-arguments">(<var class="var">filename</var>, <var class="var">propertyname</var>, <var class="var">propertyvalue</var> &hellip;)</code></span></dt>
<dd><p>Retrieve data from a parquet file.
</p>
<h4 class="subsubheading" id="Inputs"><span>Inputs</span></h4>
<p><var class="var">filename</var> - filename to read
</p>
<p><var class="var">propertyname</var>, <var class="var">propertyvalue</var> - property name/value pairs.
</p>
<p>Each property name is expected to be a string, where valid values are:
</p>
<dl class="table">
<dt>OutputType</dt>
<dd><p>String type that the data will be returned as.<br>
 &rsquo;auto&rsquo; - output as a table if table availability is available, otherwise as a structure array.<br>
 &rsquo;table&rsquo; - output as a table, or error if the functionality does not exist.<br>
 &rsquo;structure&rsquo; - output always as an array structure
 </p></dd>
<dt>SelectedVariableNames</dt>
<dd><p>An cell array of string values for the columns to retrieve. 
 </p></dd>
<dt>StartTime</dt>
<dd><p>Included for compatibility, but currently not implemented in parquetread
 </p></dd>
<dt>SampleRate</dt>
<dd><p>Included for compatibility, but currently not implemented in parquetread
 </p></dd>
<dt>TimeStep</dt>
<dd><p>Included for compatibility, but currently not implemented in parquetread
 </p></dd>
<dt>RowTimes</dt>
<dd><p>Included for compatibility, but currently not implemented in parquetread
 </p></dd>
<dt>RowFilter</dt>
<dd><p>A rowfilter for constraints on the data extraction. 
 </p></dd>
<dt>VariableNamingRule</dt>
<dd><p>Rule for variable naming:<br>
  &quot;modify&quot; — (default) Convert invalid variable names (as determined by the isvarname function) to valid column names.<br>
  &quot;preserve&quot; — Preserve variable names that are not valid identifiers such as variable names that include spaces and non-ASCII characters.
 </p></dd>
<dt>RowGroups</dt>
<dd><p>Numeric scalar or vector for the row groups to pull data from.
 </p></dd>
</dl>

<h4 class="subsubheading" id="Outputs"><span>Outputs</span></h4>
<p><var class="var">retval</var> - struct/table containing the file data.
</p>
<h4 class="subsubheading" id="Additional-Notes"><span>Additional Notes</span></h4>
<p>Row filtering and table output are implemented using rowfilter
 and table from the datatypes package. It will be loaded if
 the package is available on load of the parquet package.
</p>
<h4 class="subsubheading" id="Examples"><span>Examples</span></h4>
<p>Read data from a file
 </p><div class="example">
<pre class="example-preformatted"> <code class="code">
 data = parquetread(&quot;somefile.parquet&quot;)
 </code>
 </pre></div>

<p>Read specific columns of data from a file that has columns for Id, Name and others.
 </p><div class="example">
<pre class="example-preformatted"> <code class="code">
 data = parquetread(&quot;somefile.parquet&quot;, &quot;SelectedVariableNames&quot;, {'Id&quot;, 'Name'})
 </code>
 </pre></div>

<p>Read specific data from a file using a Rowfilter
 </p><div class="example">
<pre class="example-preformatted"> <code class="code">
 # read info from file and create a row filter
 info = parquetinfo(&quot;somefile.parquet&quot;);
 rf = rowfilter(info);
 # read data from file where Id &gt; 10
 data = parquetread(&quot;somefile.parquet&quot;, &quot;RowFilter&quot;, rf.Id &gt; 10)
 </code>
 </pre></div>


<p><strong class="strong">See also:</strong> parquetinfo.
 </p></dd></dl>{% endraw %}