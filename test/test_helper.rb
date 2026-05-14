$LOAD_PATH.unshift File.expand_path("../lib", __dir__)

require "active_record"
require "unsort_db_schema_columns"
require "minitest/autorun"

ActiveRecord::Base.establish_connection(adapter: "sqlite3", database: ":memory:")
