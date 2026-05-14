require "test_helper"
require "stringio"

class UnsortDbSchemaColumnsTest < Minitest::Test
  def setup
    conn = ActiveRecord::Base.connection
    conn.drop_table :widgets, if_exists: true
    # Deliberately add columns in a non-alphabetical order so we can detect
    # whether the dumper preserves DB-natural order or sorts by name.
    conn.create_table :widgets do |t|
      t.string  :zebra
      t.integer :alpha
      t.string  :mango
      t.integer :beta
    end
  end

  def teardown
    ActiveRecord::Base.connection.drop_table :widgets, if_exists: true
  end

  def test_columns_dump_in_natural_db_order_not_alphabetical
    out = StringIO.new
    pool = ActiveRecord::Base.connection_pool
    ActiveRecord::SchemaDumper.dump(pool, out)
    dump = out.string

    table_block = dump[/create_table "widgets".*?end/m]
    refute_nil table_block, "widgets create_table block missing from dump"

    columns = table_block.scan(/t\.\w+\s+"(\w+)"/).flatten
    assert_equal %w[zebra alpha mango beta], columns,
      "expected DB-natural column order, got #{columns.inspect}"
  end
end
