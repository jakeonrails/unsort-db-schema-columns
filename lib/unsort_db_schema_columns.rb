require "unsort_db_schema_columns/version"
require "unsort_db_schema_columns/railtie" if defined?(Rails::Railtie)
require "unsort_db_schema_columns/schema_dumper_patch" unless defined?(Rails::Railtie)
