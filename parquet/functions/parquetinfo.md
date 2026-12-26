---
layout: "default"
permalink: "/functions/11_parquetinfo/"
pkg_name: "parquet"
pkg_version: "0.0.3"
pkg_description: "Basic Octave implementation for parquet read/write"
title: "Parquet Toolkit - parquetinfo"
category: "File I/O"
func_name: "parquetinfo"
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
<dt class="deftypefn def-line" id="index-parquetinfo"><span><code class="def-type"><var class="var">retval</var> =</code> <strong class="def-name">parquetinfo</strong> <code class="def-code-arguments">(<var class="var">filename</var>)</code></span></dt>
<dd><p>Retrieve information about a parquet file.
</p>
<h4 class="subsubheading" id="Inputs"><span>Inputs</span></h4>
<p><var class="var">filename</var> - filename to read
</p>
<h4 class="subsubheading" id="Outputs"><span>Outputs</span></h4>
<p><var class="var">retval</var> - ParquetInfo object containing information about the file.
</p>
<p>The object contains the following field names:
 </p><dl class="table">
<dt>FileName</dt>
<dd><p>Filename of the file
 </p></dd>
<dt>FileSize</dt>
<dd><p>Size of the file
 </p></dd>
<dt>NumRowGroups</dt>
<dd><p>Number of row groups in the file.
 </p></dd>
<dt>RowGroupHeights</dt>
<dd><p>Number of rows in each row group
 </p></dd>
<dt>VariableNames</dt>
<dd><p>string array of the variable names
 </p></dd>
<dt>VariableTypes</dt>
<dd><p>string array of the variable types
 </p></dd>
<dt>VariableCompression</dt>
<dd><p>string array of the variable compression
 </p></dd>
<dt>VariableEncoding</dt>
<dd><p>string array of the variable encoding
 </p></dd>
<dt>Version</dt>
<dd><p>String of parquet file version (1.0 or 2.0)
 </p></dd>
</dl>


<h4 class="subsubheading" id="Examples_003a"><span>Examples:</span></h4>
<p>Read the metadata of a parquet file
 </p><div class="example">
<pre class="example-preformatted"> <code class="code">
 info = parquetinfo('somefile.parquet');
 </code>
 <kbd class="kbd">
 info =
   parquet.ParquetInfo with properties:
 
     FileName = somefile.parquet
     FileSize = 542
     NumRowGroups = 1
     RowGroupHeights = 3
     VariableNames =
     {
       [1,1] = Id
       [2,1] = Name
     }
 
     VariableTypes =
     {
       [1,1] = double
       [2,1] = string
     }
 
     VariableCompression =
     {
       [1,1] = uncompressed
       [2,1] = uncompressed
     }
 
     VariableEncoding =
     {
       [1,1] = dictionary
       [2,1] = dictionary
     }
 
     Version = 2.0
 </kbd>
 </pre></div>


<p><strong class="strong">See also:</strong> parquetread.
 </p></dd></dl>{% endraw %}