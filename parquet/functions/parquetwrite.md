---
layout: "default"
permalink: "/functions/12_parquetwrite/"
pkg_name: "parquet"
pkg_version: "0.0.2"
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
<dl class="first-deftypefn def-block">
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
<p>Currently the input properties are ignored.
</p>
<h4 class="subsubheading" id="Outputs"><span>Outputs</span></h4>
<p>N/A
</p>

<p><strong class="strong">See also:</strong> parquetread, parquetinfo.
 </p></dd></dl>