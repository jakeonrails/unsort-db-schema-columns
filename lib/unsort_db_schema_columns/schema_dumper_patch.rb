require "active_record"
require "active_record/schema_dumper"

module UnsortDbSchemaColumns
  # Restores the pre-#53281 behavior: dump columns in the order the database
  # returns them (ordinal position), instead of alphabetically by name.
  #
  # We override the entire #table method because Rails sorts inline:
  #   columns.sort_by(&:name).each do |column|
  # The body below is copied from
  # activerecord/lib/active_record/schema_dumper.rb at the Rails 8.x main
  # branch, with that single `.sort_by(&:name)` removed. Verified against
  # Rails 8.0.x. If you upgrade Rails and this gem hasn't, watch for an
  # UnexpectedRailsVersion warning at boot.
  module SchemaDumperPatch
    def table(table, stream)
      columns = @connection.columns(table)
      begin
        self.table_name = table

        tbl = StringIO.new

        # first dump primary key column
        if @connection.respond_to?(:primary_keys)
          pk = @connection.primary_keys(table)
          pk = pk.first unless pk.size > 1
        else
          pk = @connection.primary_key(table)
        end

        tbl.print "  create_table #{remove_prefix_and_suffix(table).inspect}"

        case pk
        when String
          tbl.print ", primary_key: #{pk.inspect}" unless pk == "id"
          pkcol = columns.detect { |c| c.name == pk }
          if pkcol
            pkcolspec = column_spec_for_primary_key(pkcol)
            if pkcolspec.present?
              if pkcolspec != pkcolspec.slice(:id, :default)
                pkcolspec = { id: { type: pkcolspec.delete(:id), **pkcolspec }.compact }
              end
              tbl.print ", #{format_colspec(pkcolspec)}"
            end
          end
        when Array
          tbl.print ", primary_key: #{pk.inspect}"
        else
          tbl.print ", id: false"
        end

        table_options = @connection.table_options(table)
        if table_options.present?
          tbl.print ", #{format_options(table_options)}"
        end

        tbl.puts ", force: :cascade do |t|"

        # then dump all non-primary key columns -- in NATURAL DB order, not sorted
        columns.each do |column|
          raise StandardError, "Unknown type '#{column.sql_type}' for column '#{column.name}'" unless @connection.valid_type?(column.type)
          next if column.name == pk

          type, colspec = column_spec(column)
          if type.is_a?(Symbol)
            tbl.print "    t.#{type} #{column.name.inspect}"
          else
            tbl.print "    t.column #{column.name.inspect}, #{type.inspect}"
          end
          tbl.print ", #{format_colspec(colspec)}" if colspec.present?
          tbl.puts
        end

        indexes_in_create(table, tbl)
        remaining = check_constraints_in_create(table, tbl) if @connection.supports_check_constraints?
        exclusion_constraints_in_create(table, tbl) if @connection.supports_exclusion_constraints?
        unique_constraints_in_create(table, tbl) if @connection.supports_unique_constraints?

        tbl.puts "  end"

        if remaining
          tbl.puts
          tbl.print remaining.string
        end

        stream.print tbl.string
      rescue => e
        stream.puts "# Could not dump table #{table.inspect} because of following #{e.class}"
        stream.puts "#   #{e.message}"
        stream.puts
      ensure
        self.table_name = nil
      end
    end
  end
end

ActiveRecord::SchemaDumper.prepend(UnsortDbSchemaColumns::SchemaDumperPatch)

unless ActiveRecord::VERSION::MAJOR == 8
  warn "[unsort_db_schema_columns] Tested against ActiveRecord 8.x; running on " \
       "#{ActiveRecord::VERSION::STRING}. Verify schema dumps look right; " \
       "the upstream SchemaDumper#table method may have drifted."
end
