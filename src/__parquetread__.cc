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

#include <octave/file-stat.h>

#include <arrow/util/config.h> // for version
#include <arrow/api.h>
#include <arrow/io/api.h>
#include <parquet/file_reader.h>
#include <parquet/arrow/reader.h>
#include <parquet/metadata.h>
#include <parquet/schema.h>

#include <arrow/compute/api.h>
#include <arrow/compute/initialize.h>
#include <arrow/compute/expression.h>

#include <arrow/util/config.h>
#include <parquet/types.h>

#include <arrow/util/compression.h>

namespace cp = arrow::compute;

template <typename ArrowType>
Cell arrow_column_to_cell(const std::shared_ptr<arrow::ChunkedArray>& column)
{
  Cell result(dim_vector(column->length(), 1));
  octave_idx_type pos = 0;

  for (int c = 0; c < column->num_chunks(); ++c)
    {
      auto chunk = std::static_pointer_cast<ArrowType>(column->chunk(c));

      for (int64_t i = 0; i < chunk->length(); ++i)
        {
          if (!chunk->IsNull(i))
            result(pos) = octave_value(chunk->Value(i));
	  else
            result(pos) = octave_NaN;
	  pos ++;
        }
    }
  return result;
}

Cell arrow_column_to_cellstr(const std::shared_ptr<arrow::ChunkedArray>& column)
{
  Cell result(dim_vector(column->length(), 1));
  octave_idx_type pos = 0;

  for (int c = 0; c < column->num_chunks(); ++c)
    {
      auto chunk = std::static_pointer_cast<arrow::StringArray>(
        column->chunk(c));

      for (int64_t i = 0; i < chunk->length(); ++i)
        {
	  auto scalar_result = chunk->GetScalar(i);

	  //if (!scalar_result.ok())
          //   error("%s", scalar_result.status().ToString().c_str());

          auto scalar = *scalar_result;

          if (scalar->is_valid)
            result(pos) = octave_value(scalar->ToString());
	  else
            result(pos) = octave_value(octave_NaN);

	  pos ++;
        }
    }
  return result;
}

std::string column_to_octave_type(arrow::Type::type id)
{
  std::string type = "string";
  switch (id)
    {
      case arrow::Type::INT8:
        type = "int8";
        break;
      case arrow::Type::UINT8:
        type = "uint8";
        break;
      case arrow::Type::INT16:
        type = "int16";
        break;
      case arrow::Type::UINT16:
        type = "uint16";
        break;
      case arrow::Type::INT32:
        type = "int32";
        break;
      case arrow::Type::UINT32:
        type = "iint32";
        break;
      case arrow::Type::INT64:
        type = "int64";
        break;
      case arrow::Type::UINT64:
        type = "uint64";
        break;
      case arrow::Type::DOUBLE:
        type = "double";
        break;
      case arrow::Type::FLOAT:
        type = "single";
        break;
      case arrow::Type::STRING:
      case arrow::Type::LARGE_STRING:
        type = "string";
        break;
      case arrow::Type::BOOL:
        type = "logical";
        break;
      case arrow::Type::TIMESTAMP:
        type = "timestamp";
        break;
      default:
        //std::cout << "other type: " << (int)id <<  "\n";
        break;
    }
  return type;
}

arrow::Result<cp::Expression>
octave_to_expression(const octave_value& value)
{
    std::shared_ptr<arrow::Scalar> scalar;

    if (value.is_string())
      {
        scalar = std::make_shared<arrow::StringScalar>(
            value.string_value());
      }
    else 
      {
        if (value.numel() != 1)
          return arrow::Status::Invalid("value currently must be scalar");

        if (value.is_bool_scalar())
          scalar = std::make_shared<arrow::BooleanScalar>(
            value.bool_value());
        else if (value.is_int8_type())
          scalar = std::make_shared<arrow::Int8Scalar>(
            value.int8_scalar_value());
        else if (value.is_uint8_type())
          scalar = std::make_shared<arrow::UInt8Scalar>(
            value.uint8_scalar_value());
        else if (value.is_int16_type())
          scalar = std::make_shared<arrow::Int16Scalar>(
            value.int16_scalar_value());
        else if (value.is_uint16_type())
          scalar = std::make_shared<arrow::UInt16Scalar>(
            value.uint16_scalar_value());
        else if (value.is_int32_type())
          scalar = std::make_shared<arrow::Int32Scalar>(
            value.int32_scalar_value());
        else if (value.is_uint32_type())
          scalar = std::make_shared<arrow::UInt32Scalar>(
            value.uint32_scalar_value());
        else if (value.is_int64_type())
          scalar = std::make_shared<arrow::Int64Scalar>(
            value.int64_scalar_value());
        else if (value.is_uint64_type())
          scalar = std::make_shared<arrow::UInt64Scalar>(
            value.uint64_scalar_value());
        else if (value.is_real_scalar())
          scalar = std::make_shared<arrow::DoubleScalar>(
            value.double_value());
        else
          return arrow::Status::Invalid("Unsupported Octave value type");
      }

   return cp::literal(scalar);
}

cp::Expression
make_row_filter(const std::string& rowname,
                const std::string& comparetype,
                const cp::Expression& val)
{
  auto field = cp::field_ref(rowname);

  //std::cout << "make_row_filter " << field.ToString()  << " " << comparetype << " " << val.ToString()  << std::endl;

  if (comparetype == "==")
    return cp::equal(field, val);
  else if (comparetype == "!=")
    return cp::not_equal(field, val);
  else if (comparetype == "<")
    return cp::less(field, val);
  else if (comparetype == "<=")
    return cp::less_equal(field, val);
  else if (comparetype == ">")
    return cp::greater(field, val);
  else if (comparetype == ">=")
    return cp::greater_equal(field, val);

  throw std::invalid_argument("Unsupported comparison operator " + comparetype);
}

cp::Expression process_rowfilter (const octave_map &om)
{
  octave_value left = om.getfield("left")(0);
  octave_value right = om.getfield("right")(0);
  std::string comparetype = om.getfield("type")(0).string_value();

  if (comparetype == "|" || comparetype == "&")
    {
      cp::Expression lexp = process_rowfilter(left.map_value());
      cp::Expression rexp = process_rowfilter(right.map_value());
      if (comparetype == "|")
        return cp::or_(lexp, rexp);
      if (comparetype == "&")
        return cp::and_(lexp, rexp);
    }
  else if (comparetype == "!")
    { 
      cp::Expression lexp = process_rowfilter(left.map_value());
      return cp::not_(lexp);
    }
  else
    {
      auto value = octave_to_expression(right);

      if (!value.ok())
        throw std::runtime_error(value.status().ToString());

      return make_row_filter(left.string_value(), comparetype, *value);
    }

  return cp::literal(true);
}


// PKG_ADD: autoload ("__parquetread__", "__octave_parquet__.oct");
DEFUN_DLD(__parquetread__, args, nargout,
"-*- texinfo -*-\n \
@deftypefn {Function File} {} __parquetread__\n \
Private function\n \
@end deftypefn")
{
  octave_value ret;
  
  std::vector<std::string> columnnames;
  std::vector<int> row_groups;
  std::string outputtype = "auto";
  octave_map rowfilter;

  if (args.length () < 0 || !args(0).is_string())
    {
      error ("__parquetread__: expected input filename as string");
      return ret;
    }
  else if (args.length() > 2 && (args.length() & 1)  == 0)
    {
      error ("Expected property name/value pairs");
          return octave_value ();
    }
  else if (args.length() > 2)
    {
      // go through the properties
      for (int i=1;i<args.length();i+=2)
        {
          // first pair should be a property name
          if (! args (i).is_string ())
            {
              error ("Expected property name string");
              return octave_value ();
            }

          std::string name = args (i).string_value ();
          octave_value val = args (i+1);

          if (name == "SelectedVariableNames")
            {
              if (val.iscellstr())
	        {
		  Array<std::string> cell = val.cellstr_value();
	          for (octave_idx_type i=0;i<cell.numel();i++)
	            columnnames.push_back(cell(i));
	        }
	      else if (val.is_string())
	        columnnames.push_back(val.string_value());
 	      else
                {
		  error("Expected SelectedVariableNames as a string or cellstr");
                  return octave_value();
                }
            }
          else if (name == "RowTimes")
            {
            }
          else if (name == "StartTime")
            {
            }
          else if (name == "SampleRate")
            {
            }
          else if (name == "TimeStep")
            {
            }
          else if (name == "RowStep")
            {
            }
          else if (name == "RowFilter")
            {
              rowfilter = val.map_value();
            }
          else if (name == "VariableNamingRule")
            {
            }
          else if (name == "RowGroups")
            {
	      dim_vector dims = val.dims();
	      if (val.is_real_scalar())
	        {
                  double value = val.double_value();

                  if (!std::isfinite(value) ||
                      value < 1 ||
                      value != std::floor(value))
                    {
                      error("RowGroups must contain positive integers");
                      return octave_value();
                    }

                  row_groups.push_back(static_cast<int>(value - 1));
	        }
	      else if (val.is_real_matrix() && dims.ndims() == 2 && (dims(0) == 1 || dims(1) == 1))
	        {
                  NDArray values = val.array_value();
                  if (values.ndims() > 2)
                    {
                      error("RowGroups must be a vector");
		      return octave_value();
		    }
                  for (octave_idx_type i = 0; i < values.numel(); ++i)
                    {
                      double value = values(i);
                      if (!std::isfinite(value) ||
                          value < 1 ||
                          value != std::floor(value))
                        {
                          error("RowGroups must contain positive integers");
			  return octave_value();
			}
                      row_groups.push_back(static_cast<int>(value - 1));
                    }
	        }
	      else
	        {
		  error("Expected RowGroups  as a scalar or vector");
	          return octave_value();
	        }
            }
          else if (name == "OutputType")
            {
	      if (!val.is_string())
	        {
		  error("Expected OutputType as a string");
		  return octave_value();
	        }
	      else
	        {
	          outputtype = val.string_value();
	          if (outputtype != "auto" && outputtype != "table" && outputtype != "timetable" && outputtype != "struct")
	            {
		      error("Expected OutputType as a auto, table, struct or timetable");
	              return octave_value();
	            }
	        }
            }
          else
            {
	      warning("Unknown property name '%s' - ignoring", name.c_str());
            }
        }
     }

  std::string filename = args(0).string_value();
  try
    {
      auto input_result = arrow::io::ReadableFile::Open(filename);

      if (!input_result.ok())
        //error("%s", input_result.status().ToString().c_str());
	throw std::runtime_error(input_result.status().ToString());

      std::shared_ptr<arrow::io::ReadableFile> input =
        *input_result;

      // Open the native Parquet reader
      auto parquet_reader =
        parquet::ParquetFileReader::Open(input);

      // Create the Arrow reader from the existing Parquet reader
      std::unique_ptr<parquet::arrow::FileReader> reader;

#if ARROW_VERSION < 23000000
      auto status = parquet::arrow::FileReader::Make(
        arrow::default_memory_pool(),
        std::move(parquet_reader),
        &reader);

      if (!status.ok())
        //error("%s", status.ToString().c_str());
        throw std::runtime_error(status.ToString());
#else

      auto mresult = parquet::arrow::FileReader::Make(
        arrow::default_memory_pool(),
        std::move(parquet_reader));

      if (!mresult.ok())
        //error("%s", result.status().ToString().c_str());
        throw std::runtime_error(mresult.status().ToString());

      reader = std::move(*mresult);
#endif

      // get column indices etc 
      std::vector<int> column_indices;
      auto metadata = reader->parquet_reader()->metadata();
      auto schema = metadata->schema();

      if (columnnames.size() == 0)
        {
          for (int col = 0; col < schema->num_columns(); ++col)
            column_indices.push_back(col);
        }
      else
        {
          for (int col = 0; col < columnnames.size(); ++col)
            {
              std::string column_name = columnnames[col];
              int index= -1;
              for (int i = 0; i < schema->num_columns(); ++i)
                {
                  auto column = schema->Column(i);

                  if (column->name() == column_name)
                    {
                      index = i;
                      break;
                    }
                }

              if (index == -1)
                throw std::runtime_error(std::string("Unknown variable name '") + column_name + "'");
              else
                column_indices.push_back(index);
            }
        }

      if (row_groups.size() == 0)
        {
          for (int i = 0; i < metadata->num_row_groups(); ++i)
            row_groups.push_back(i);
        }
      else
        {
          // verify valid values
          for (int i = 0; i < row_groups.size(); ++i)
            {
              if (row_groups[i] >= metadata->num_row_groups())
                throw std::runtime_error(std::string("RowGroups index exceeds the number of row groups"));
            }
        }

      // Read the table
      std::shared_ptr<arrow::Table> table;

#if ARROW_VERSION >= 24000000
      auto result = reader->ReadRowGroups(
        row_groups, column_indices);

      if (!result.ok())
        //error("%s", result.status().ToString().c_str());
        throw std::runtime_error(result.status().ToString());

      table = *result;
#else
      auto status = reader->ReadRowGroups(
        row_groups, column_indices, &table);

      if (!status.ok())
        //error("%s", status.ToString().c_str());
        throw std::runtime_error(status.ToString());
#endif

      // row filter
      if (! rowfilter.isempty())
        {
          auto status = arrow::compute::Initialize();

          if (!status.ok())
            throw std::runtime_error(status.ToString());

          arrow::compute::Expression filter = process_rowfilter(rowfilter);

          auto batches = table->CombineChunksToBatch();
          if (!batches.ok())
            throw std::runtime_error(batches.status().ToString());

          arrow::compute::ExecBatch batch(**batches);

          auto bound_filter = filter.Bind(*table->schema());

          if (!bound_filter.ok())
            throw std::runtime_error(bound_filter.status().ToString());

          auto mask = arrow::compute::ExecuteScalarExpression(
            *bound_filter, batch);

          if (!mask.ok())
            throw std::runtime_error(mask.status().ToString());

          auto filtered = arrow::compute::Filter(
            arrow::Datum(table), *mask);

          if (!filtered.ok())
            throw std::runtime_error(filtered.status().ToString());

          table = filtered->table();
        }

      octave_map info;
      for (int col = 0; col < table->num_columns(); ++col)
        {
          std::string type = column_to_octave_type(table->field(col)->type()->id());
          auto column = table->column(col);

          if (type == "double")
            {
              Cell cell = arrow_column_to_cell<arrow::DoubleArray>(column);
              info.setfield(table->field(col)->name(), cell);
            }
          else if (type == "single")
            {
              Cell cell = arrow_column_to_cell<arrow::FloatArray>(column);
              info.setfield(table->field(col)->name(), cell);
            }
          else  if (type == "logical")
            {
              Cell cell = arrow_column_to_cell<arrow::BooleanArray>(column);
              info.setfield(table->field(col)->name(), cell);
            }
          else  if (type == "int8")
            {
              Cell cell = arrow_column_to_cell<arrow::Int8Array>(column);
              info.setfield(table->field(col)->name(), cell);
            }
          else  if (type == "uint8")
            {
              Cell cell = arrow_column_to_cell<arrow::UInt8Array>(column);
              info.setfield(table->field(col)->name(), cell);
            }
          else  if (type == "int16")
            {
              Cell cell = arrow_column_to_cell<arrow::Int16Array>(column);
              info.setfield(table->field(col)->name(), cell);
            }
          else  if (type == "uint16")
            {
              Cell cell = arrow_column_to_cell<arrow::UInt16Array>(column);
              info.setfield(table->field(col)->name(), cell);
            }
          else  if (type == "int32")
            {
              Cell cell = arrow_column_to_cell<arrow::Int32Array>(column);
              info.setfield(table->field(col)->name(), cell);
            }
          else  if (type == "uint32")
            {
              Cell cell = arrow_column_to_cell<arrow::UInt32Array>(column);
              info.setfield(table->field(col)->name(), cell);
            }
          else  if (type == "int64")
            {
              Cell cell = arrow_column_to_cell<arrow::Int64Array>(column);
              info.setfield(table->field(col)->name(), cell);
            }
          else  if (type == "uint64")
            {
              Cell cell = arrow_column_to_cell<arrow::UInt64Array>(column);
              info.setfield(table->field(col)->name(), cell);
            }
          else
           {
             Cell cell = arrow_column_to_cellstr(column);
             info.setfield(table->field(col)->name(), cell);
           }
        }

      ret = info;
    }
  catch (const std::exception& e)
    {
      error("Error reading file %s", e.what());
    }
  return ret;
}

