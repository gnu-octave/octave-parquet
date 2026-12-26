// Copyright (C) 2024 John Donoghue <john.donoghue@ieee.org>
//
// This program is free software; you can redistribute it and/or modify it under
// the terms of the GNU General Public License as published by the Free Software
// Foundation; either version 3 of the License, or (at your option) any later
// version.
//
// This program is distributed in the hope that it will be useful, but WITHOUT
// ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
// FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License for more
// details.
//
// You should have received a copy of the GNU General Public License along with
// this program; if not, see <http://www.gnu.org/licenses/>.

#include <iostream>
#include <sstream>
#include <ctype.h>
#include <cmath>
#include <octave/oct.h>
#include <octave/version.h>
#include <octave/defun-dld.h>

#include <octave/oct-map.h>
#include "octave/ov-struct.h"

#ifdef HAVE_CONFIG_H
#  include "./config.h"
#endif

#ifdef HAVE_OCTAVE_INTERPRETER_H
# include <octave/interpreter.h>
#endif

#include <octave/file-stat.h>

#include <arrow/util/config.h> // for version
#include <arrow/api.h>
#include <arrow/io/api.h>
#include <parquet/file_writer.h>
#include <parquet/arrow/writer.h>
#include <parquet/metadata.h>
#include <parquet/schema.h>

#include <arrow/util/config.h>
#include <parquet/types.h>

#include <arrow/util/compression.h>

arrow::Compression::type string_to_compression(std::string &s)
{
  std::transform (s.begin (), s.end (), s.begin (), ::tolower);

  arrow::Result<arrow::Compression::type> result =
    arrow::util::Codec::GetCompressionType (s);

  if (! result.ok ())
    {
      std::string err = "Invalid compression type '" + s + "'";
      throw std::runtime_error(err);
    }

  parquet::Compression::type comp =
    static_cast<parquet::Compression::type> (*result);

  return comp;
}

std::shared_ptr<arrow::Array>
column_to_parquet(octave_value v)
{
  std::unique_ptr<arrow::ArrayBuilder> builder;
  auto pool = arrow::default_memory_pool();
  std::vector<int64_t> rows;

  arrow::Status status;
  std::shared_ptr<arrow::Array> array;

  if (v.is_matrix_type())
    {
      // TODO: handling 2d data
	  
      if (v.is_int32_type())
        {
          arrow::Int32Builder builder;

          int32NDArray data = v.int32_array_value();
          for (octave_idx_type idx=0;idx<data.numel();++idx)
	    status = builder.Append(data(idx));

          status = builder.Finish(&array);
        }
      else
        {
          arrow::DoubleBuilder builder;
          NDArray data = v.array_value();
          for (octave_idx_type idx=0;idx<data.numel();++idx)
            {
	      if (std::isnan(data(idx)))
	        status = builder.AppendNull();
	      else
	        status = builder.Append(data(idx));
           }
         status = builder.Finish(&array);
       }
    }
  else
    {
      string_vector data = v.string_vector_value();
      arrow::StringBuilder builder;
      for (octave_idx_type idx=0;idx<data.numel();++idx)
	status = builder.Append(data(idx));
      status = builder.Finish(&array);
    }

  if (!status.ok())
    error("%s", status.ToString().c_str());

  return array;
}

// PKG_ADD: autoload ("__parquetwrite__", "__octave_parquet__.oct");
DEFUN_DLD(__parquetwrite__, args, nargout,
"-*- texinfo -*-\n \
@deftypefn {Function File} {} __parquetwrite__\n \
Private function\n \
@end deftypefn")
{
  octave_value ret;
  
  string_vector columnnames;
  string_vector columncompression;
  string_vector columnencoding;
  std::vector<int64_t> rows;
  std::string outputtype = "auto";
  std::string version = "2.0";

  if (args.length () < 1 || !args(0).is_string())
    {
      error ("__parquetwrite__: expected input filename as string");
      return ret;
    }

  if (args.length () < 2 || !args(1).isstruct())
    {
      error ("__parquetwrite__: expected input data as struct");
      return ret;
    }

  if (args.length () > 2)
    {
      // go through the properties
      for (int i=2;i<args.length();i+=2)
        {
          // first pair should be a property name
          if (! args (i).is_string ())
            {
              error ("Expected property name string");
              return octave_value ();
            }

          std::string name = args (i).string_value ();
          octave_value val = args (i+1);

          if (name == "Version")
            {
              version = val.string_value();
            }
          else if (name == "VariableNames")
            {
              if (val.is_string())
                columnnames.append(val.string_value());
              else
                columnnames = val.string_vector_value();
            }
          else if (name == "VariableCompression")
            {
              if (val.is_string())
                columncompression.append(val.string_value());
              else
                columncompression = val.string_vector_value();
            }
          else if (name == "VariableEncoding")
            {
              if (val.is_string())
                columnencoding.append(val.string_value());
              else
                columnencoding = val.string_vector_value();
            }
	  else if (name == "RowGroupHeights")
            {
              if (val.is_scalar_type())
                {
                  rows.push_back(val.int64_value());
                }
	      else
                {
                  NDArray data = val.array_value ();
                  for (int i = 0; i < data.numel (); i++)
                    rows.push_back(static_cast<int64_t>(data(i)));
                }
            }
        }
    }

  std::string filename = args(0).string_value();

  octave_map structval = args(1).map_value();
  string_vector fieldnames = structval.fieldnames();

  if (columnnames.numel() == 0)
    {
      for (octave_idx_type i=0;i<structval.nfields();i++)
      {
        columnnames.append(fieldnames(i));
      }
    }

  if (columnencoding.numel() == 0)
    {
      columnencoding.append(std::string("auto"));
    }

  if (columncompression.numel() == 0)
    columncompression.append(std::string("snappy"));

  try
    {
      arrow::Status status;

      arrow::SchemaBuilder schema_builder;
      arrow::ArrayVector columns;

      for (octave_idx_type i=0;i<structval.nfields();i++)
        {
	  // if 1x1 cell - get value of it, else assuming the cell is the data
	  std::shared_ptr<arrow::Array> data; 
	  data = column_to_parquet(structval.contents(i)(0));
	  status = schema_builder.AddField(arrow::field(columnnames(i), data->type()));
	  columns.push_back(data);
        }

      auto schema = schema_builder.Finish();
      auto table = arrow::Table::Make(
        schema.ValueOrDie(),
        columns
      );

      if (rows.size() == 0)
        {
          rows.push_back(table->num_rows());
        }

      // Open output file
      std::shared_ptr<arrow::io::OutputStream> outfile;
#if ARROW_VERSION >= 1000000
      // Arrow 1.0 and later: Result API
      auto result =
        arrow::io::FileOutputStream::Open(filename);

      if (!result.ok())
        error("%s", result.status().ToString().c_str());

      outfile = *result;
#else
    // Older Arrow: Status API
      status = arrow::io::FileOutputStream::Open(
        filename, &outfile);

      if (!status.ok())
        error("%s", status.ToString().c_str());
#endif

      //int64_t chunk_size = table->num_rows ();

      parquet::WriterProperties::Builder props_builder;

      props_builder.version (version == "1.0"
        ? parquet::ParquetVersion::PARQUET_1_0
        : parquet::ParquetVersion::PARQUET_2_6);

      if (columncompression.numel() == 1)
        {
          props_builder.compression(string_to_compression(columncompression(0)));
        }
      else
        {
          for (octave_idx_type i=0;i<structval.nfields();i++)
            {
              props_builder.compression (columnnames(i), string_to_compression(columncompression(i)));
            }
        }

      for (octave_idx_type i=0;i<structval.nfields();i++)
        {
          std::string encoding = columnencoding.numel() == 1 ? columnencoding(0) : columnencoding(i);
          if (encoding == "auto" || encoding == "dictionary")
            props_builder.enable_dictionary (columnnames(i));
	  else if (encoding == "plain")
            props_builder.disable_dictionary (columnnames(i));
        }

      auto props = props_builder.build();;

      auto arrow_props = parquet::ArrowWriterProperties::Builder ()
        .build ();

      // Open Parquet writer
      auto writer_result = parquet::arrow::FileWriter::Open (
        *table->schema (),
        arrow::default_memory_pool (),
        outfile,
        props,
        arrow_props
      );

      if (!writer_result.ok ())
        error ("%s", writer_result.status ().ToString ().c_str ());

      auto writer = std::move (writer_result).ValueOrDie ();

      // Write individual row groups
      int64_t offset = 0;

      for (const auto& chunk_size : rows)
        {
          if (chunk_size < 0 || offset + chunk_size > table->num_rows ())
            error ("Invalid RowGroupHeights");

          auto chunk = table->Slice (offset, chunk_size);

          status = writer->WriteTable (*chunk, chunk_size);

          if (!status.ok ())
            error ("%s", status.ToString ().c_str ());

          offset += chunk_size;
        }

      if (offset != table->num_rows ())
        error ("RowGroupHeights does not match number of table rows");

      // Close Parquet writer
      status = writer->Close ();

      if (!status.ok ())
        error ("%s", status.ToString ().c_str ());

      // Close output file
      status = outfile->Close();

      if (!status.ok())
        error("%s", status.ToString().c_str());

    }
  catch (const std::exception& e)
    {
      error("Error %s", e.what());
    }

  return ret;
}

