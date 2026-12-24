// Copyright (C) 2026 John Donoghue <john.donoghue@ieee.org>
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

#include <parquet/file_reader.h>
#include <parquet/metadata.h>
#include <parquet/schema.h>
#include <parquet/types.h>

#include <arrow/util/config.h>
#include <arrow/io/file.h>
#include <arrow/util/compression.h>

std::string compression_to_string(parquet::Compression::type codec)
{
    return arrow::util::Codec::GetCodecAsString(codec);
}

std::string column_to_octave_type(const parquet::ColumnDescriptor* column)
{
    auto logical = column->logical_type();
    auto physical = column->physical_type();

    if (logical && logical->is_string())
        return "string";

    if (logical && logical->is_date())
        return "datetime";

    if (logical && logical->is_timestamp())
        return "datetime";

    if (logical && logical->is_time())
        return "duration";

    if (logical && logical->is_decimal())
        return "decimal";

    switch (physical)
    {
        case parquet::Type::BOOLEAN:
            return "logical";

        case parquet::Type::INT32:
            return "int32";

        case parquet::Type::INT64:
            return "int64";

        case parquet::Type::FLOAT:
            return "single";

        case parquet::Type::DOUBLE:
            return "double";

        case parquet::Type::BYTE_ARRAY:
            return "uint8";

        case parquet::Type::FIXED_LEN_BYTE_ARRAY:
            return "uint8";

        case parquet::Type::INT96:
            return "datetime";

        default:
            return "unknown";
    }
}

std::string parquet_version_to_string(parquet::ParquetVersion::type version)
{
    switch (version)
    {
        case parquet::ParquetVersion::PARQUET_1_0:
            return "1.0";

#if ARROW_VERSION < 6000000
        case parquet::ParquetVersion::PARQUET_2_0:
            return "2.0";
#else
        case parquet::ParquetVersion::PARQUET_2_4:
        case parquet::ParquetVersion::PARQUET_2_6:
            return "2.0";
#endif

        default:
            return "unknown";
    }
}

// PKG_ADD: autoload ("__parquetinfo__", "__octave_parquet__.oct");
DEFUN_DLD(__parquetinfo__, args, nargout,
"-*- texinfo -*-\n \
@deftypefn {} {} __parquetinfo__\n \
Private function\n \
@end deftypefn")
{
  octave_value ret;
  
  if (args.length () != 1 || !args(0).is_string())
    {
      error ("__parquetinfo__: expected input filename as string");
      return ret;
    }

  std::string filename = args(0).string_value();

  try
    {
      // open file fize
      auto file = arrow::io::ReadableFile::Open(filename);
      if (!file.ok())
        throw std::runtime_error(file.status().ToString());

      auto size = (*file)->GetSize();
      if (!size.ok())
      throw std::runtime_error(size.status().ToString());

      int64_t filesize = *size;

      // read the footer metadata.
      auto reader = parquet::ParquetFileReader::Open(*file);

      auto metadata = reader->metadata();
      auto schema = metadata->schema();

      Cell VariableNames(dim_vector(schema->num_columns(), 1));
      Cell VariableTypes(dim_vector(schema->num_columns(), 1));
      Cell VariableEncoding(dim_vector(schema->num_columns(), 1));
      Cell VariableCompression(dim_vector(schema->num_columns(), 1));

      for (int i = 0; i < schema->num_columns(); ++i)
        {
          auto column = schema->Column(i);
	  VariableNames(i) = std::string(column->name());
	  VariableTypes(i) = column_to_octave_type(column);
          
	  auto chunk = metadata->RowGroup(0)->ColumnChunk(i);
          auto compression = chunk->compression();
	  VariableCompression(i) = compression_to_string(compression);

        }

      ColumnVector RowGroupHeights(metadata->num_row_groups());
      for (int j = 0; j < schema->num_columns(); ++j)
        {
          bool dictionary  = false;

          for (int i = 0; i < metadata->num_row_groups(); ++i)
            {
              auto column = metadata->RowGroup(i)->ColumnChunk(j);
              auto compression = column->compression();
              auto encodings = column->encodings();
              auto stats = column->encoding_stats();

             for (const auto& stat : column->encoding_stats())
               {
                 if (stat.page_type == parquet::PageType::DATA_PAGE ||
                     stat.page_type == parquet::PageType::DATA_PAGE_V2)
                   {

                     if (stat.encoding == parquet::Encoding::RLE_DICTIONARY ||
                        stat.encoding == parquet::Encoding::PLAIN_DICTIONARY)
                       dictionary = true;
                  }
               }
            }

          if (dictionary)
            VariableEncoding(j) = std::string("dictionary");
          else
            VariableEncoding(j) = std::string("plain");
        }

      for (int i = 0; i < metadata->num_row_groups(); ++i)
        {
          RowGroupHeights(i) = metadata->RowGroup(i)->num_rows();
        }

      octave_map info;
      info.setfield("FileName", octave_value(filename));
      info.setfield("FileSize", octave_value(filesize));

      info.setfield("NumRowGroups", octave_value(metadata->num_row_groups()));
      info.setfield("RowGroupHeights", octave_value(RowGroupHeights));

      info.setfield("VariableNames", octave_value(VariableNames));
      info.setfield("VariableTypes", octave_value(VariableTypes));
      info.setfield("VariableCompression", octave_value(VariableCompression));
      info.setfield("VariableEncoding", octave_value(VariableEncoding));
      info.setfield("Version", octave_value(parquet_version_to_string(metadata->version())));
      ret = info;
    }
  catch (const std::exception& e)
    {
      std::string err = std::string("Failed to read file: ") + std::string(e.what());
      error(err.c_str());
    }
  return ret;
}

