---
layout: "default"
permalink: "/functions/12_parquetwrite/"
pkg_name: "parquet"
pkg_version: "0.0.3"
pkg_description: "Basic Octave implementation for parquet read/write"
title: "Parquet Toolkit - parquetwrite"
category: "File I/O"
func_name: "parquetwrite"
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
<dt class="deftypefn def-line" id="index-parquetwrite"><span><strong class="def-name">parquetwrite</strong> <code class="def-code-arguments">(<var class="var">filename</var>, <var class="var">data</var>)</code></span></dt>
<dt class="deftypefnx def-cmd-deftypefn def-line" id="index-parquetwrite-1"><span><strong class="def-name">parquetwrite</strong> <code class="def-code-arguments">(<var class="var">filename</var>, <var class="var">data</var>, <var class="var">propertyname</var>, <var class="var">propertyvalue</var> &hellip;)</code></span></dt>
<dd><p>Write data to a parquet file.
</p>
<h4 class="subsubheading" id="Inputs"><span>Inputs</span></h4>
<p><var class="var">filename</var> - filename to write
</p>
<p><var class="var">data</var> - data to write to file (either a table or a structure)
</p>
<p><var class="var">propertyname</var>, <var class="var">propertyvalue</var> - property name/value pairs.
</p>
<p>Currently the most properties are ignored, with the exceptions of:
 </p><dl class="table">
<dt>Version</dt>
<dd><p>Set the version using either &quot;1.0&quot; or &quot;2.0&quot;
 </p></dd>
<dt>RowGroupHeights</dt>
<dd><p>Scalar or vector for height of each row group. The sum of the row groups must match the
 number of rows in the data. 
 </p></dd>
<dt>VariableNames</dt>
<dd><p>String array of variable names to use instead of the table/struct column names. If specified,
 it must have the same number of values as the columns in the data.
 </p></dd>
<dt>VariableCompression</dt>
<dd><p>String or string array of compression to use. If it is a string, it will be applied to all columns.
 If it is an array of strings, there must be a compression string specified for each column.<br>
 Known compression types are:
 &rsquo;snappy&rsquo; (default), &rsquo;brotli&rsquo;, &rsquo;zstd&rsquo;, &rsquo;gzip&rsquo; and &rsquo;uncompressed&rsquo;
 </p></dd>
<dt>VariableEncoding</dt>
<dd><p>String or string array of encoding to use. If it is a string, it will be applied to all columns.
 If it is an array of strings, there must be an encoding string specified for each column.<br>
 Known encoding types are:
 &rsquo;auto&rsquo; (default), &rsquo;dictionary&rsquo; and &rsquo;plain&rsquo;
 </p></dd>
</dl>

<h4 class="subsubheading" id="Outputs"><span>Outputs</span></h4>
<p>N/A
</p>
<h4 class="subsubheading" id="Examples"><span>Examples</span></h4>
<p>Write a structure to a file
 </p><div class="example">
<pre class="example-preformatted"> <code class="code">
   data = struct(&quot;Id&quot;, {[1,2,3]}, &quot;Name&quot;, {{'Name A','Name2','Name 3'}});
   parquetwrite(&quot;test.parquet&quot;, data);
 </code>
 </pre></div>

<p>Write a table to a file
 </p><div class="example">
<pre class="example-preformatted"> <code class="code">
  Id = {1;2;3};
  Name = {'Name A';'Name2';'Name 3'};
  data = table(Id, Name);
  parquetwrite(&quot;test.parquet&quot;, data);
 </code>
 </pre></div>

<p>Write a structure to a version 1 file
 </p><div class="example">
<pre class="example-preformatted"> <code class="code">
   data = struct(&quot;Id&quot;, {[1,2,3]}, &quot;Name&quot;, {{'Name A','Name2','Name 3'}});
   parquetwrite(&quot;test.parquet&quot;, data, &quot;version&quot;, &quot;1.0&quot;);
 </code>
 </pre></div>


<p><strong class="strong">See also:</strong> parquetread, parquetinfo.
 </p></dd></dl>{% endraw %}